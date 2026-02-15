#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

#Function for find the element in the database otherwise print 
: '
  Function Testing
  #1 - Compare if types equal number and make the query -- Check
  #2 - Compare if gt 2 character(it means its a name) -- check
  #3 - Else, makes query for symbol -- CHECK
'
findElement() {
#1 
if [[ $1 =~ ^[0-9]+$ ]]
then
FIND_ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE atomic_number=$1")
echo "$FIND_ATOMIC_NUMBER"
#2
elif [[ ${#1} -gt 2 ]]
then
FIND_NAME=$($PSQL "SELECT atomic_number FROM elements WHERE name = '$1'")
echo "$FIND_NAME"
else
FIND_SYMBOL=$($PSQL "SELECT atomic_number FROM elements WHERE symbol = '$1'")
echo "$FIND_SYMBOL" 
fi
}

: '
  Argument Validation Testing
  #1 - Check if argument is empty (no input provided) -- Check
  #2 - If empty, print error message and exit program -- Check
  #3 - If not empty, continue to element search -- Check
'
# Argument validation
if [[ -z $1 ]]
then
echo "Please provide an element as an argument."
exit 0
fi

: '
  Element Search Testing
  #1 - Call findElement function with user input -- Check
  #2 - Store returned atomic_number in ELEMENT variable -- Check
  #3 - Check if ELEMENT is empty (element not found) -- Check
  #4 - If empty, print "not found" message -- Check
  #5 - If found, proceed to query full element info -- Check
'
#Finds the atomic_number of the finded element
ELEMENT=$(findElement "$1")
if [[ -z $ELEMENT ]]
then
echo "I could not find that element in the database."
else

: '
  Query Full Information Testing
  #1 - JOIN elements, properties, and types tables -- Check
  #2 - Match by atomic_number from ELEMENT variable -- Check
  #3 - Retrieve all required fields (atomic_number, name, symbol, type, mass, melting, boiling) -- Check
  #4 - Store result in FIND_INFO variable -- Check
'
#QUERY find info
FIND_INFO=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius
FROM elements
JOIN properties USING(atomic_number)
JOIN types USING(type_id)
WHERE atomic_number=$ELEMENT;") 

: '
  Output Formatting Testing
  #1 - Parse FIND_INFO using pipe delimiter -- Check
  #2 - Assign each field to corresponding variable (ATOMIC_NUMBER, NAME, SYMBOL, TYPE, MASS, MELTING, BOILING) -- Check
  #3 - Format output string with all element information -- Check
  #4 - Print complete formatted sentence to user -- Check
'
#While for print info 
echo "$FIND_INFO"  | while  IFS="|"   read  ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING
do
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
done  
fi

