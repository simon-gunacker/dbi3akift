# Task 1
https://dbdiagram.io/home
Add `task1_db_diagramm.sql` for drawn diagram.

# Task 2
- Created a `book_author` table in case of multiple authors
- Added `house_nr` and `door` for address
- Publication year presumably is only for the year, not a specific date
- Publisher location is presumably just a city name
- Added loan administrator first and second name to keep atomic values 
    (unless only last name is needed)

# Task 3
Separated the book into `book_edition` and `book_copy` to differenciate 
between the book edition and the printed individual book (phisical copy).
As the phisical copy doesn't depend on the book edition, it needed to 
be separated.

# Task 4
Moved the publisher out of `book_edition` as publisher location depends on 
publisher name not on the `book_edition.id`.

Created administrator table as the `processing_department` depends on the 
administrator, not on the loan.