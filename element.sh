#!/bin/bash

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  # Query the database
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    # Argument is a number (atomic number)
    RESULT=$(psql -U postgres -d periodic_table -t -c "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius FROM elements e JOIN properties p ON e.atomic_number = p.atomic_number JOIN types t ON p.type_id = t.type_id WHERE e.atomic_number = $1;")
  else
    # Argument is a string (symbol or name)
    RESULT=$(psql -U postgres -d periodic_table -t -c "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius FROM elements e JOIN properties p ON e.atomic_number = p.atomic_number JOIN types t ON p.type_id = t.type_id WHERE e.symbol = '$1' OR e.name = '$1';")
  fi

  # Check if element was found
  if [[ -z $RESULT ]]
  then
    echo "I could not find that element in the database."
  else
    # Parse the result
    echo "$RESULT" | while read ATOMIC_NUMBER BAR NAME BAR SYMBOL BAR TYPE BAR MASS BAR MELTING BAR BOILING
    do
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    done
  fi
fi