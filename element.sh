#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  echo -e "Please provide an element as an argument."
else
  # match the symbol, name or atomic_number with symbol or name from elements table
  ELEMENT=$($PSQL "SELECT atomic_number, name, symbol FROM elements WHERE name = '$1' OR  symbol = '$1' OR atomic_number::TEXT = '$1';")
  # Get the atomic number name and symbol from element
  IFS='|' read ATOMIC_NUMBER NAME SYMBOL <<< $ELEMENT

  if [[ -z $ATOMIC_NUMBER ]]
  then
    echo -e "I could not find that element in the database."
  else
    # get the details of the element from properties
    ELEMENT_INFO=$($PSQL "SELECT type_id,atomic_mass,melting_point_celsius, boiling_point_celsius FROM properties WHERE properties.atomic_number = $ATOMIC_NUMBER ")

    # Get the type mass mp and bp from element_info from properties
    IFS='|' read TYPE_ID MASS MP BP  <<< "$ELEMENT_INFO"


    TYPE=$($PSQL "SELECT type FROM types WHERE type_id = $TYPE_ID")

    
    echo -e "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MP celsius and a boiling point of $BP celsius."
  fi

fi
