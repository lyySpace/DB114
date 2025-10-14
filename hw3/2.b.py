import duckdb
import pandas as pd
import matplotlib.pyplot as plt
from pathlib import Path

CSV_ANSWERS   = "./ONLINE_LEARNING_CSV/answers.csv"         

QUESTION_ID = "QuestionID"
USER_ID = "UserID"
IS_CORRECT = "IsCorrect"
COST_TIME = "CostTime"
CREATED_AT = "CreatedAt"

OUT_Q2B_FIG = "q2b_scores_bar.png"

con = duckdb.connect()

# import CSV to DuckDB tables
con.execute(f"""
    CREATE OR REPLACE TABLE answers AS
    SELECT * FROM read_csv_auto('{CSV_ANSWERS}', header=True, IGNORE_ERRORS=True);
""")

per_question = con.execute(f"""
    SELECT
        {QUESTION_ID} AS qid,
        COUNT(*) AS total_attempts,
        SUM(CASE WHEN {IS_CORRECT} = 1 THEN 1 ELSE 0 END) AS total_correct
    FROM answers
    GROUP BY {QUESTION_ID}
""").df()

HardQuestion = per_question.loc[
    (per_question["total_attempts"] >= 1000) & (per_question["total_correct"] <= 500),
    "qid"
].tolist()

placeholders = ",".join(["?"] * len(HardQuestion))
StudentAnswerRank = con.execute(f"""
    WITH first_correct AS (
      SELECT
        {QUESTION_ID} AS qid,
        {USER_ID}    AS uid,
        {COST_TIME}  AS cost,
        {CREATED_AT} AS atime,
        ROW_NUMBER() OVER (
          PARTITION BY {QUESTION_ID}, {USER_ID}
          ORDER BY {CREATED_AT} ASC
        ) AS rn
      FROM answers
      WHERE {IS_CORRECT} = 1
      AND {QUESTION_ID} IN ({placeholders})
    ),
    ranked AS (        
      SELECT
        qid, uid, cost, atime,
        ROW_NUMBER() OVER (
          PARTITION BY qid
          ORDER BY cost ASC, atime ASC
        ) AS pos
      FROM first_correct
      WHERE rn = 1
    )
    SELECT qid, uid, cost, atime, pos
    FROM ranked
    WHERE pos <= 3                  
    ORDER BY qid, pos;
""", HardQuestion).df()

Point = con.execute("""
    WITH points AS (
      SELECT
        uid,
        CASE pos WHEN 1 THEN 4 
            WHEN 2 THEN 2
            WHEN 3 THEN 1
            ElSE 0
        END AS p
        FROM StudentAnswerRank  
    )   
    SELECT
        uid,
        SUM(p) AS total_points
    FROM points
    GROUP BY uid
    HAVING SUM(p) >= 5
    ORDER BY total_points DESC, uid ASC
""").df()


plt.figure()
plt.bar(Point["uid"].astype(str), Point["total_points"])
plt.xlabel("Learner ID")
plt.ylabel("Total Points")
plt.xticks(ha="center")
plt.savefig(OUT_Q2B_FIG)