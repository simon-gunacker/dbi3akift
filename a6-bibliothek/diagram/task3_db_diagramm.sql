Table member {
  id INTEGER [primary key]
  -- index INTEGER -- What is it for?
  first_name TEXT
  last_name TEXT
  email TEXT
  phone TEXT -- due to +
  street TEXT
  house_nr TEXT -- assuming it is for postal services
  door INTEGER -- assuming it is for postal services
  postal_code INTEGER
  city TEXT
  member_since DATE
  status TEXT
  unpaid_fee INTEGER
}

Table book_edition {
  id INTEGER [primary key]
  isbn TEXT
  -- index INTEGER -- What for?
  publication_year INTEGER -- Only year
  publisher_name TEXT
  publisher_location TEXT
  title TEXT
  category TEXT
}

Table book_copy {
  id INTEGER [primary key]
  book_edition_id INTEGER
  copy_nr INTEGER
  shelf_location TEXT
  condition TEXT
  availability bool
  return_date DATE
}

-- In case of multiple authors
Table book_authors {
  id INTEGER [primary key]
  book_edition_id INTEGER
  author TEXT
}

Table loan {
  id INTEGER [primary key]
  member_id INTEGER
  book_copy_id INTEGER
  -- index INTEGER -- What for?
  loan_date DATE
  due_date DATE
  overdue_fee INTEGER
  return_date DATE
  administrator_first_name TEXT
  administrator_last_name TEXT
  processing_department TEXT
}

Table reservation {
  id INTEGER [primary key]
  member_id INTEGER
  book_copy_id INTEGER
  reserved_on DATE
  valid_until DATE
  status TEXT
}

Table log {
  id INTEGER [primary key]
  table varchar
  action TEXT
  data_id INTEGER
  old_value TEXT
  new_value TEXT
  timestamp DATE
  user TEXT
}

Ref: member.id < reservation.member_id
Ref: member.id < loan.member_id
Ref: book_copy.id < loan.book_copy_id
Ref: book_copy.id < reservation.book_copy_id
Ref: book_edition.id < book_authors.book_edition_id
Ref: book_edition.id < book_copy.id
