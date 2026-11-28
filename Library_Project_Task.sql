select * from books;

select * from branch;

select * from employees;

select * from issued_status;

select * from members;

select * from return_status;




-- project task 

-- Task 1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"



insert into books(isbn, book_title, category, rental_price, status, author, publisher)
values
('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
select * from books;






--Task 2: Update an Existing Member's Address


 UPDATE members
 set member_address = '155 Main St'
 where member_id = 'C101';
 select * from members;




--Task 3: Delete a Record from the Issued Status Table -- Objective: Delete the record with issued_id = 'IS107' from the issued_status table.



delete from issued_status
where issued_id = 'IS107'


select * from issued_status
where issued_id = 'IS107'





--Task 4: Retrieve All Books Issued by a Specific Employee -- Objective: Select all books issued by the employee with emp_id = 'E101'.



select * from issued_status
where issued_emp_id = 'E101'






--Task 5: List Members Who Have Issued More Than One Book -- Objective: Use GROUP BY to find members who have issued more than one book.



select * from members;
select * from issued_status



select 
		member_name,
		issued_member_id,
 		count(issued_id) as total_book_issued
from members
join issued_status on member_id =  issued_member_id
group by 1, 2
having count(issued_id) > 1
order by issued_member_id



 


--Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**


select * from issued_status;


CREATE TABLE book_cnts
AS
select 
	b.isbn,
	b.book_title,
	count(ist.issued_id) as no_issued
from books as b
join issued_status as ist
on ist.issued_book_isbn = b.isbn
group by 1, 2


select * from book_cnts;









---Task 7. Retrieve All Books in a Specific Category:



select * from books
where category = 'Classic'





--Task 8: Find Total Rental Income by Category:



select 
	b.category,
	sum(b.rental_price),
	count(*)
from books as b
join
issued_status as ist
on ist.issued_book_isbn = b.isbn
group by 1







--Task 9 : List Members Who Registered in the Last 180 Days:


select * from members
where reg_date >= current_date - interval '180 days'

insert into members(member_id, member_name, member_address, reg_date)
VALUES
('C275', 'yazan', '145 Main St', '2026-10-10'),
('C276', 'motaz', '144 Main St', '2026-09-09');









--10 List Employees with Their Branch Manager's Name and their branch details:
  
SELECT 
	e1.*,
	b.manager_id,
	e2.emp_name as manger
FROM employees as e1
JOIN
branch as b
ON b.branch_id = e1.branch_id
JOIN
employees as e2
ON b.manager_id = e2.emp_id







--Task 11. Create a Table of Books with Rental Price Above a Certain Threshold 7USD :


CREATE TABLE books_price_greater_than_seven
AS
SELECT * from books
WHERE rental_price > 7


select * from
books_price_greater_than_seven







--Task 12: Retrieve the List of Books Not Yet Returned

select 
	distinct ist.issued_book_name
from issued_status as ist
left join
return_status as rs
on ist.issued_id = rs.issued_id
where rs.return_id is null





/*Task 13: Identify Members with Overdue Books
Write a query to identify members who have overdue books (assume a 30-day return period). 
Display the member's_id, member's name, book title, issue date, and days overdue.*/




 --issued_status == members == books == return_status
 --filter books wich is return
 --overdue > 30

 

select * from issued_status;

select * from books;

select * from return_status;

select * from members;


-- member's_id, member's name, book title, issue date, and days overdue

SELECT current_date;

 
 SELECT 
 	ist.issued_member_id,
	 m.member_name,
	 bk.book_title,
	 ist.issued_date,
	 --rs.return_date,
	 current_date - ist.issued_date as over_dues_days
	from issued_status as ist
join
	members as m
 	on m.member_id = ist.issued_member_id
JOIN
	books as bk
	on bk.isbn = ist.issued_book_isbn
LEFT JOIN 
	return_status as rs
	on rs.issued_id = ist.issued_id
WHERE 
	rs.return_date is null
	and
	( current_date - ist.issued_date) > 30

order by 1










/*Task 14: Update Book Status on Return
Write a query to update the status of books in the books table to "Yes" when they are returned 
(based on entries in the return_status table).*/





CREATE OR REPLACE PROCEDURE add_return_records(p_return_id VARCHAR(10), p_issued_id VARCHAR(10))
LANGUAGE plpgsql AS $$

DECLARE
    v_isbn VARCHAR(50);
    v_book_name VARCHAR(80);
    
BEGIN
    
    INSERT INTO return_status(return_id, issued_id, return_date)
    VALUES
    (p_return_id, p_issued_id, CURRENT_DATE);
	
    SELECT 
        issued_book_isbn,
        issued_book_name
        INTO
        v_isbn,
        v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;
	
    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;
	
    RAISE NOTICE 'Thank you for returning the book: %', v_book_name;
    
END;
$$


-- Testing FUNCTION add_return_records


-- SELECT * FROM books
-- WHERE isbn = '978-0-307-58837-1';

-- SELECT * FROM issued_status
-- WHERE issued_book_isbn = '978-0-307-58837-1';

-- SELECT * FROM return_status
-- WHERE issued_id = 'IS135';


-- calling function 
CALL add_return_records('RS138', 'IS135');

-- calling function 
CALL add_return_records('RS148', 'IS140');



-- select * from books
-- JOIN issued_status
-- on
-- isbn = issued_book_isbn
-- where issued_id = 'IS140'











/*Task 15: Branch Performance Report
Create a query that generates a performance report 
for each branch, showing the number of books issued, the number of books returned, 
and the total revenue generated from book rentals.*/




select * from branch;

select * from issued_status;

select * from employees;

select * from books;

select * from return_status;





CREATE TABLE branch_reports
AS
SELECT 
    b.branch_id,
    b.manager_id,
    COUNT(ist.issued_id) as number_book_issued,
    COUNT(rs.return_id) as number_of_book_return,
    SUM(bk.rental_price) as total_revenue
FROM issued_status as ist
JOIN 
employees as e
ON e.emp_id = ist.issued_emp_id
JOIN
branch as b
ON e.branch_id = b.branch_id
LEFT JOIN
return_status as rs
ON rs.issued_id = ist.issued_id
JOIN 
books as bk
ON ist.issued_book_isbn = bk.isbn
GROUP BY 1, 2;

SELECT * FROM branch_reports;







/*
Task 16: CTAS: Create a Table of Active Members
Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued 
at least one book in the last 2 months.
*/





DROP table active_members
CREATE TABLE active_members
AS
SELECT * FROM members
WHERE member_id IN (
		SELECT 
        	DISTINCT issued_member_id   
        	FROM issued_status
       	 	WHERE issued_date >= CURRENT_DATE - INTERVAL '5 year'
 );


SELECT * FROM active_members;








/*
Task 17: Find Employees with the Most Book Issues Processed
Write a query to find the top 3 employees who have processed the most book issues. Display the employee 
name, number of books processed, and their branch.*/


select * from issued_status;
select * from branch;
select * from employees;



select 
		e.emp_name,
		br.branch_id,
		count(ist.issued_book_name) as total_books_issued
	from employees as e
join 
issued_status as ist
on
ist.issued_emp_id = e.emp_id
join
branch as br
on
br.branch_id = e.branch_id
group by 1, 2;








/*
Task 18: Identify Members Issuing High-Risk Books
Write a query to identify members who have issued books more than twice with the status "damaged" in the books table. 
Display the member name, book title, and the number of times they've issued damaged books.
*/



SELECT * from return_status
select * from issued_status;
select * from books;
select * from members;


SELECT	
		m.member_name,
		b.book_title,
		count(*) as times_danaged
	from issued_status as ist
join 
members as m
ON
m.member_id = ist.issued_member_id
join 
books as b
on
b.isbn = ist.issued_book_isbn
where b.status = 'no'
group by 1, 2
















/*
Task 19: Stored Procedure Objective: 
Create a stored procedure to manage the status of books in a library system.
Description: Write a stored procedure that updates the status of a book in the library based on its issuance. 
The procedure should function as follows: 
The stored procedure should take the book_id as an input parameter. 
The procedure should first check if the book is available (status = 'yes'). 
If the book is available, it should be issued, and the status in the books table should be updated to 'no'. 
If the book is not available (status = 'no'), 
the procedure should return an error message indicating that the book is currently not available.
*/






CREATE OR REPLACE PROCEDURE issue_book
		(p_issued_id VARCHAR(10), p_issued_member_id VARCHAR(30), p_issued_book_isbn VARCHAR(30), p_issued_emp_id VARCHAR(10))
LANGUAGE plpgsql
AS $$
DECLARE
    v_status VARCHAR(10);
BEGIN
    SELECT 									
        status                      
        INTO                        
        v_status
    FROM books
    WHERE isbn = p_issued_book_isbn;
    IF v_status = 'yes' THEN
       INSERT INTO issued_status(issued_id, issued_member_id, issued_date, issued_book_isbn, issued_emp_id)
        VALUES
        (p_issued_id, p_issued_member_id, CURRENT_DATE, p_issued_book_isbn, p_issued_emp_id);
        UPDATE books
            SET status = 'no'
        WHERE isbn = p_issued_book_isbn;
        RAISE NOTICE 'Book records added successfully for book isbn : %', p_issued_book_isbn;
    ELSE
        RAISE NOTICE 'Sorry to inform you the book you have requested is unavailable book_isbn: %', p_issued_book_isbn;
    END IF;
END;
$$
CALL issue_book('IS155', 'C108', '978-0-553-29698-2', 'E104');

CALL issue_book('IS156', 'C108', '978-0-375-41398-8', 'E104');
CALL issue_book('IS157', 'C108', '978-0-06-112008-4', 'E104');
CALL issue_book('IS136', 'C108', '978-0-7432-7357-1', 'E104');


SELECT * FROM books
where isbn = '978-0-553-29698-2'

SELECT * FROM books
WHERE isbn = '978-0-06-112008-4'


select * from books

select * from books
where isbn = '978-0-06-112008-4'

--978-0-7432-7357-1
select * from issued_status
where issued_book_isbn = '978-0-7432-7357-1'





/*Task 20: Create Table As Select (CTAS) Objective: 
Create a CTAS (Create Table As Select) query to identify overdue books and calculate fines.

Description: Write a CTAS query to create a new table that 
lists each member and the books they have issued but not 
returned within 30 days. The table should include:
The number of overdue books. The total fines, with each day's fine calculated at $0.50. 
The number of books issued by each member. 
The resulting table should show: Member ID Number of overdue books Total fines
*/



DROP TABLE IF EXISTS overdue_books_fines;

CREATE TABLE overdue_books_fines AS
SELECT
    m.member_id,
    COUNT(i.issued_id) AS number_of_books_issued,
    COUNT(i.issued_id) FILTER (
        WHERE r.return_id IS NULL
          AND CURRENT_DATE - i.issued_date > 30
    ) AS overdue_books_count,
    COALESCE(
        SUM(
            CASE
                WHEN r.return_id IS NULL
                     AND CURRENT_DATE - i.issued_date > 30
                THEN (CURRENT_DATE - i.issued_date - 30) * 0.50
                ELSE 0
            END
        ),
        0
    ) AS total_fines
FROM members AS m
LEFT JOIN issued_status AS i
    ON m.member_id = i.issued_member_id
LEFT JOIN return_status AS r
    ON i.issued_id = r.issued_id
GROUP BY m.member_id;




