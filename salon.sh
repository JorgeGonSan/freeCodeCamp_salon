#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  else
    echo -e "\nWelcome to My Salon, how can I help you?"
  fi

 
  $PSQL "SELECT service_id, name FROM services ORDER BY service_id" | while IFS='|' read A B
  do
    echo "$A) $B"
  done

  read SERVICE_ID_SELECTED
}


MAIN_MENU


SERVICE_ID_VALID=$($PSQL "SELECT service_id FROM services WHERE service_id = $SERVICE_ID_SELECTED")

while [[ -z $SERVICE_ID_VALID ]]
do
  MAIN_MENU "I could not find that service. What would you like today?"
  SERVICE_ID_VALID=$($PSQL "SELECT service_id FROM services WHERE service_id = $SERVICE_ID_SELECTED")
done


echo -e "\nWhat's your phone number?"
read CUSTOMER_PHONE

READ_CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

if [[ -z "$READ_CUSTOMER_ID" ]]
then
  echo -e "\nWhat's your name?"
  read CUSTOMER_NAME
  $PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')"
  READ_CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
fi


echo -e "\nWhat time would you like your appointment?"
read SERVICE_TIME

$PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($READ_CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')"


SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id = $READ_CUSTOMER_ID")
echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."