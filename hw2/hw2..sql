-- (a)
SELECT b.Card_no, b.Name, COUNT(l.Card_no) AS LoanRec
FROM BORROWER b
LEFT JOIN BOOK_LOANS l
  ON l.Card_no = b.Card_no
  AND l.Branch_id = :Assigned_branch_id
GROUP BY b.Card_no, b.Name
ORDER BY LoanRec DESC;

-- (b)
SELECT br.Branch_id, br.Branch_name, COUNT(l.Branch_id) AS LoanRec
FROM LIBRARY_BRANCH AS br
LEFT JOIN BOOK_LOANS AS l
  ON l.Branch_id = br.Branch_id
  AND l.Date_out >= DATE '2024-01-01'
  AND l.Date_out <  DATE '2025-01-01'  
GROUP BY br.Branch_id, br.Branch_name
ORDER BY LoanRec DESC;

-- (c)
WITH Branch2024 AS (  
  SELECT l.Branch_id, COUNT(*) AS cnt
  FROM BOOK_LOANS AS l
  WHERE l.Date_out >= DATE '2024-01-01'
    AND l.Date_out <  DATE '2025-01-01'
  GROUP BY l.Branch_id
),
TopBranch AS (        
  SELECT b2024.Branch_id
  FROM Branch2024 AS b2024
  WHERE b2024.cnt = (SELECT MAX(cnt) FROM Branch2024)
),
Authors AS (  
  SELECT a.Book_id, COUNT(DISTINCT a.Author_name) AS author_cnt
  FROM BOOK_AUTHORS AS a
  GROUP BY a.Book_id
),
BookLoansTop AS ( 
  SELECT l.Book_id, l.Branch_id, COUNT(*) AS LoanRec
  FROM BOOK_LOANS AS l
  JOIN TopBranch AS tb ON tb.Branch_id = l.Branch_id
  WHERE l.Date_out >= DATE '2024-01-01'
    AND l.Date_out <  DATE '2025-01-01'
  GROUP BY l.Book_id, l.Branch_id
)
SELECT TopBranch.Branch_id,                
       bc.Book_id,
       b.Title,
       COALESCE(Authors.author_cnt, 0) AS author_cnt,
       bc.No_of_copies,
       COALESCE(BookLoansTop.LoanRec, 0) AS LoanRec
FROM BOOK_COPIES AS bc
JOIN TopBranch                  
  ON TopBranch.Branch_id = bc.Branch_id               
JOIN BOOK AS b
  ON b.Book_id = bc.Book_id
LEFT JOIN Authors 
  ON Authors.Book_id = bc.Book_id
LEFT JOIN BookLoansTop 
  ON BookLoansTop.Book_id = bc.Book_id 
  AND BookLoansTop.Branch_id = bc.Branch_id
ORDER BY LoanRec DESC;



-- (d)
SELECT b.Book_id,
       b.Title,
       br.Branch_name,
       bc.No_of_copies
FROM BOOK AS b
JOIN BOOK_COPIES AS bc
  ON bc.Book_id = b.Book_id
JOIN LIBRARY_BRANCH AS br
  ON br.Branch_id = bc.Branch_id
WHERE 1 = (
  SELECT COUNT(DISTINCT ba.Author_name)
  FROM BOOK_AUTHORS AS ba
  WHERE ba.Book_id = b.Book_id
);


-- (e)
-- 先新增 Date_return 欄位
ALTER TABLE BOOK_LOANS
ADD COLUMN Date_return DATE;  

-- 查詢每本書在每個分館的可借閱數量
SELECT b.Title,
       br.Branch_name,
        (bc.No_of_copies - COUNT(bl.Book_id)) AS available_copies
FROM BOOK_COPIES AS bc
JOIN BOOK AS b
  ON b.Book_id = bc.Book_id
JOIN LIBRARY_BRANCH AS br
  ON br.Branch_id = bc.Branch_id
LEFT JOIN BOOK_LOANS AS bl 
  ON  bl.Book_id = b.Book_id  
  AND bl.Branch_id = bc.Branch_id
  AND bl.Date_return IS NULL
GROUP BY b.Title, br.Branch_name, bc.No_of_copies;




----------------------------------


-- 4b
CREATE TABLE PUBLISHER (
  Name  VARCHAR(100) PRIMARY KEY,
  Address VARCHAR(200) NOT NULL,
  Phone ARCHAR(20)
);

CREATE TABLE LIBRARY_BRANCH (
  Branch_id INT PRIMARY KEY,
  Branch_name VARCHAR(100) NOT NULL,
  Address VARCHAR(200) NOT NULL UNIQUE
);

CREATE TABLE BORROWER (
  Card_no INT PRIMARY KEY,
  Name  VARCHAR(100) NOT NULL,
  Address VARCHAR(200) NOT NULL,
  Phone VARCHAR(20)
);

CREATE TABLE BOOK (
  Book_id INT PRIMARY KEY,
  Title VARCHAR(255) NOT NULL,
  Publisher_name  VARCHAR(100) NOT NULL, 
  RFOREIGN KEY (Publisher_name) REFERENCES PUBLISHER(Name)
);

CREATE TABLE BOOK_AUTHORS (
  Book_id INT,
  Author_name  VARCHAR(100),
  PRIMARY KEY (Book_id, Author_name),
  FOREIGN KEY (Book_id) REFERENCES BOOK(Book_id)
);

CREATE TABLE BOOK_COPIES (
  Book_id INT,
  Branch_id INT,
  No_of_copies  INT NOT NULL CHECK (No_of_copies >= 1),
  PRIMARY KEY (Book_id, Branch_id),
  FOREIGN KEY (Book_id) REFERENCES BOOK(Book_id),
  FOREIGN KEY (Branch_id) REFERENCES LIBRARY_BRANCH(Branch_id)
);

CREATE TABLE BOOK_LOANS (
  Book_id INT,
  Branch_id INT,
  Card_no INT,
  Date_out  DATE,
  Due_date  DATE NOT NULL,
  Date_return DATE,
  PRIMARY KEY (Book_id, Branch_id, Card_no, Date_out),
  FOREIGN KEY (Book_id) REFERENCES BOOK(Book_id),
  FOREIGN KEY (Branch_id) REFERENCES LIBRARY_BRANCH(Branch_id),
  FOREIGN KEY (Card_no) REFERENCES BORROWER(Card_no)
);



