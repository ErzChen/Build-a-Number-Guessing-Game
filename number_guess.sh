#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
NUMBER_TO_GUESS=$(($RANDOM % 1000 + 1))
GUESSES=0

echo "Enter your username:"
read USERNAME
USER_DATA=$($PSQL "SELECT * FROM users WHERE username = '$USERNAME'")

if [[ $USER_DATA ]]
then
  IFS="|" read -r USERNAME USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
else
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USERNAME_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  BEST_GAME=""
fi

ADD_GAMES_PLAYED_RESULT=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME'")
echo "Guess the secret number between 1 and 1000:"

GUESS=""
while [[ $GUESS != $NUMBER_TO_GUESS ]]
do
  read GUESS
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi
  ((GUESSES++))
  if (( GUESS > NUMBER_TO_GUESS ))
  then
    echo "It's higher than that, guess again:"
  elif (( GUESS < NUMBER_TO_GUESS ))
  then
    echo "It's lower than that, guess again:"
  fi
done

if [[ -z $BEST_GAME || $GUESSES -lt $BEST_GAME ]]
then
  SET_BEST_RESULT=$($PSQL "UPDATE users SET best_game = $GUESSES WHERE username = '$USERNAME'")
fi

echo "You guessed it in $GUESSES tries. The secret number was $NUMBER_TO_GUESS. Nice job!"
