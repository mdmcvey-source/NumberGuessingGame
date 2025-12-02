#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Check if user exists
USER_RESULT=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_RESULT ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME')" > /dev/null
  USER_RESULT=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME'")
else
  IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_RESULT"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Extract updated info
IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_RESULT"

# Generate random number 1–1000
SECRET=$(( RANDOM % 1000 + 1 ))

echo "Guess the secret number between 1 and 1000:"

GUESSES=0

while true
do
  read GUESS

  # Validate integer
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  GUESSES=$(( GUESSES + 1 ))

  if [[ $GUESS -eq $SECRET ]]
  then
    echo "You guessed it in $GUESSES tries. The secret number was $SECRET. Nice job!"
    break
  elif [[ $GUESS -gt $SECRET ]]
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done

# Update games played
NEW_GAMES=$(( GAMES_PLAYED + 1 ))
$PSQL "UPDATE users SET games_played=$NEW_GAMES WHERE user_id=$USER_ID" > /dev/null

# Update best game if needed
if [[ -z $BEST_GAME || $GUESSES -lt $BEST_GAME ]]
then
  $PSQL "UPDATE users SET best_game=$GUESSES WHERE user_id=$USER_ID" > /dev/null
fi

