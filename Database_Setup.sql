-- Library Management System Project 2


-- creating brance table


drop table if exists branch;
create table branch
		(
			branch_id VARCHAR(20) primary key,	
			manager_id VARCHAR(20),
			branch_address VARCHAR(50),
			contact_no VARCHAR(20)
		);

truncate table public.branch restart identity cascade;
select * from public.branch;

alter table branch
alter column contact_no type VARCHAR(25)



drop table if exists employees cascade;
create table employees
		(
			emp_id VARCHAR(20) primary key,
			emp_name  VARCHAR(25),
			position VARCHAR(25),
			salary	int,
			branch_id VARCHAR(25)

		);

alter table employees
alter column salary type float;

select * from employees;

drop table if exists books cascade;
create table books
		(
			isbn VARCHAR(20) primary key,	
			book_title VARCHAR(60),
			category VARCHAR(10),	
			rental_price float,
			status VARCHAR(15),	
			author VARCHAR(30),	
			publisher VARCHAR(50)

		);

alter table books
alter column category type VARCHAR(30);



drop table if exists members cascade;
create table members
			(
				member_id VARCHAR(10) primary key,	
				member_name	VARCHAR(30),
				member_address VARCHAR(50),	
				reg_date date
			);

select * from members;



drop table if exists issued_status cascade;
create table issued_status 
		(
			issued_id VARCHAR(10) primary key,	
			issued_member_id VARCHAR(10),	
			issued_book_name VARCHAR(75),	
			issued_date	date,
			issued_book_isbn VARCHAR(25),	
			issued_emp_id VARCHAR(10)
		);
select * from issued_status;



drop table if exists return_status;
create table return_status
		(
			return_id VARCHAR(10)primary key,	
			issued_id VARCHAR(10),	
			return_book_name VARCHAR(75),	
			return_date	date,
			return_book_isbn VARCHAR(50)
		);

select * from return_status;




-- foreign key
alter table	issued_status
add constraint fk_members 
foreign key (issued_member_id)
references members(member_id);



alter table	issued_status
add constraint fk_books 
foreign key (issued_book_isbn)
references books(isbn);



alter table	issued_status
add constraint fk_employees
foreign key (issued_emp_id)
references employees(emp_id);


alter table	employees
add constraint fk_branch
foreign key (branch_id)
references branch(branch_id);


alter table	return_status
add constraint fk_issued_status
foreign key (issued_id)
references issued_status(issued_id);

delete from return_status
where issued_id not in (select issued_id from issued_status)






		