#!/bin/bash
# Salon appointment scheduler
# Define PSQL connection
PSQL="psql --username=freecodecamp --dbname=salon --tuples-only --no-align -c"
echo -e "\n~~~~~ Salon Appointment Scheduler ~~~~~\n"

# Set a main menu variable
MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  # define the services query
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")

  echo "$SERVICES" | while IFS="|" read SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # Prompt a messege to get a selection of service
  echo -e "\nPlease select a service"
  read SERVICE_ID_SELECTED

  # Check if the service selected exist
  SERVICE_EXISTS=$($PSQL "SELECT service_id FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  # if service_id_select doesn't exist and SERVICE_EXIST is null
  if [[ -z $SERVICE_EXISTS ]]
  then
    MAIN_MENU "Please select a valid  service number."
    return
  fi

  # Promt a messege to get a phone
  echo -e "\nPlease enter your phone number"
  read CUSTOMER_PHONE

  # get if CUSTOMER_PHONE exists
  CUSTOMER_EXISTS=$($PSQL "SELECT customer_id, name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
 
  if [[ -z $CUSTOMER_EXISTS ]]
  then

    # Prompt a messege to get a Customer name if its not in the record
    echo -e "\nWe can not find your phone number in our records, What's your name?"
    read CUSTOMER_NAME

    # insert into customers
    $PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')"

    # reselect customer_id
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  else

    # Existing flow customer
    IFS="|" read CUSTOMER_ID CUSTOMER_NAME <<< "$CUSTOMER_EXISTS"
  fi

  # Prompt a messege to get a service time 
  echo -e "\nPlease enter a time:"
  read SERVICE_TIME

  # Insert an appointment
  $PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')"

  # Get the service_NAME
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  # Prompt the final messege
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."

}

MAIN_MENU