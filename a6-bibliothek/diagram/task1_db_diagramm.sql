Table member {
  id INTEGER [primary key]
  index INTEGER
  first_name TEXT
  last_name TEXT
  email TEXT
  phone INTEGER
  street TEXT
  postal_code INTEGER
  city TEXT
  member_since DATE
  status TEXT
  unpaid_fees INTEGER
}

Table book {
  id INTEGER [primary key]
  isbn TEXT
  index INTEGER
  copy_nr INTEGER
  years_of_publication DATE
  authors TEXT
  publisher_name TEXT
  publisher_location TEXT
  title TEXT
  category TEXT
  shelf_location TEXT
  condition TEXT
  availability bool
  return_date DATE
}

Table loan {
  id INTEGER [primary key]
  member_id INTEGER
  book_id INTEGER
  index INTEGER
  loan_date DATE
  due_date DATE
  overdue_fee INTEGER
  return_date DATE
  processing_person_name TEXT
  processing_department TEXT
}

Table reservation {
  id INTEGER [primary key]
  member_id INTEGER
  book_id INTEGER
  reserved_on DATE
  valid_until DATE
  status TEXT
}

Table log {
  id INTEGER [primary key]
  table varchar
  action TEXT
  record_id INTEGER
  old_value TEXT
  new_value TEXT
  timestamp DATE
  user TEXT
}

Ref: member.id < reservation.member_id
Ref: member.id < loan.member_id
Ref: book.isbn < loan.book_id
Ref: book.isbn < reservation.book_id
