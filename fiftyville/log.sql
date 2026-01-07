-- Keep a log of any SQL queries you execute as you solve the mystery.


-- Check crimes at the specified time and place
SELECT street, day, month, year, description FROM crime_scene_reports
WHERE (street = 'Humphrey Street' AND day = 28 AND month = 7 AND year = 2025)
;
-- +-----------------+-----+-------+------+--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------+
-- |     street      | day | month | year |                                                                                                       description                                                                                                        |
-- +-----------------+-----+-------+------+--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------+
-- | Humphrey Street | 28  | 7     | 2025 | Theft of the CS50 duck took place at 10:15am at the Humphrey Street bakery. Interviews were conducted today with three witnesses who were present at the time – each of their interview transcripts mentions the bakery. |
-- | Humphrey Street | 28  | 7     | 2025 | Littering took place at 16:36. No known witnesses.                                                                                                                                                                       |
-- +-----------------+-----+-------+------+--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------+


-- check the intervews from the theft day
SELECT day, month, year, name, transcript FROM interviews
WHERE (day = 28 AND month = 7 AND year = 2025)
;
-- +-----+-------+------+---------+---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------+
-- | day | month | year |  name   |                                                                                                                                                     transcript                                                                                                                                                      |
-- +-----+-------+------+---------+---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------+
-- | 28  | 7     | 2025 | Jose    | “Ah,” said he, “I forgot that I had not seen you for some weeks. It is a little souvenir from the King of Bohemia in return for my assistance in the case of the Irene Adler papers.”                                                                                                                               |
-- | 28  | 7     | 2025 | Eugene  | “I suppose,” said Holmes, “that when Mr. Windibank came back from France he was very annoyed at your having gone to the ball.”                                                                                                                                                                                      |
-- | 28  | 7     | 2025 | Barbara | “You had my note?” he asked with a deep harsh voice and a strongly marked German accent. “I told you that I would call.” He looked from one to the other of us, as if uncertain which to address.                                                                                                                   |
-- | 28  | 7     | 2025 | Ruth    | Sometime within ten minutes of the theft, I saw the thief get into a car in the bakery parking lot and drive away. If you have security footage from the bakery parking lot, you might want to look for cars that left the parking lot in that time frame.                                                          |
-- | 28  | 7     | 2025 | Eugene  | I don't know the thief's name, but it was someone I recognized. Earlier this morning, before I arrived at Emma's bakery, I was walking by the ATM on Leggett Street and saw the thief there withdrawing some money.                                                                                                 |
-- | 28  | 7     | 2025 | Raymond | As the thief was leaving the bakery, they called someone who talked to them for less than a minute. In the call, I heard the thief say that they were planning to take the earliest flight out of Fiftyville tomorrow. The thief then asked the person on the other end of the phone to purchase the flight ticket. |
-- | 28  | 7     | 2025 | Lily    | Our neighboring courthouse has a very annoying rooster that crows loudly at 6am every day. My sons Robert and Patrick took the rooster to a city far, far away, so it may never bother us again. My sons have successfully arrived in Paris.                                                                        |
-- +-----+-------+------+---------+---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------+


-- Interviews mention backery so we check its security log within 10 minutes of the tetfh [10.15 - 10.25]
SELECT day, month, year, minute, hour, activity, license_plate FROM bakery_security_logs
WHERE (day = 28 AND month = 7 AND year = 2025 AND activity = 'exit' AND hour = 10 AND minute BETWEEN 15 AND 20)
;
-- +-----+-------+------+--------+------+----------+---------------+
-- | day | month | year | minute | hour | activity | license_plate |
-- +-----+-------+------+--------+------+----------+---------------+
-- | 28  | 7     | 2025 | 16     | 10   | exit     | 5P2BI95       |
-- | 28  | 7     | 2025 | 18     | 10   | exit     | 94KL13X       |
-- | 28  | 7     | 2025 | 18     | 10   | exit     | 6P58WS2       |
-- | 28  | 7     | 2025 | 19     | 10   | exit     | 4328GD8       |
-- | 28  | 7     | 2025 | 20     | 10   | exit     | G412CB7       |
-- +-----+-------+------+--------+------+----------+---------------+


-- show who owns which car
SELECT name, license_plate FROM people
WHERE license_plate IN (
    SELECT license_plate FROM bakery_security_logs
    WHERE day = 28 AND month = 7 AND year = 2025 AND activity = 'exit' AND hour = 10 AND minute BETWEEN 15 AND 25
)
;
-- +---------+---------------+
-- |  name   | license_plate |
-- +---------+---------------+
-- | Vanessa | 5P2BI95       |
-- | Barry   | 6P58WS2       |
-- | Iman    | L93JTIZ       |
-- | Sofia   | G412CB7       |
-- | Luca    | 4328GD8       |
-- | Diana   | 322W7JE       |
-- | Kelsey  | 0NTHK55       |
-- | Bruce   | 94KL13X       |
-- +---------+---------------+


-- because of the witness statement we should now check the withdrawals done at the atm on Legget Street
SELECT name, amount FROM atm_transactions
JOIN bank_accounts ON atm_transactions.account_number = bank_accounts.account_number
JOIN people ON bank_accounts.person_id = people.id
WHERE day = 28 AND month = 7 AND year = 2025 AND transaction_type = 'withdraw' AND atm_transactions.atm_location = 'Leggett Street'
;
-- +---------+--------+
-- |  name   | amount |
-- +---------+--------+
-- | Bruce   | 50     |
-- | Diana   | 35     |
-- | Brooke  | 80     |
-- | Kenny   | 20     |
-- | Iman    | 20     |
-- | Luca    | 48     |
-- | Taylor  | 60     |
-- | Benista | 30     |
-- +---------+--------+


-- Crossreference the data from bakery logs and banking to restrict the number of suspects to those who eft the bakery and also withdrew money
SELECT name FROM people
WHERE license_plate IN (
    SELECT license_plate FROM bakery_security_logs
    WHERE day = 28 AND month = 7 AND year = 2025 AND activity = 'exit'AND hour = 10 AND minute BETWEEN 15 AND 25
)
AND id IN (
    SELECT person_id FROM bank_accounts
    JOIN atm_transactions ON atm_transactions.account_number = bank_accounts.account_number
    WHERE day = 28 AND month = 7 AND year = 2025 AND transaction_type = 'withdraw' AND atm_location = 'Leggett Street'
);
-- +-------+
-- | name  |
-- +-------+
-- | Iman  |
-- | Luca  |
-- | Diana |
-- | Bruce |
-- +-------+


-- Look up for all the calls of the day of the tefth that lasts less than a minute
SELECT caller, receiver, duration FROM phone_calls
WHERE day = 28 AND month = 7 AND year = 2025 AND duration < 60
;
-- +----------------+----------------+----------+
-- |     caller     |    receiver    | duration |
-- +----------------+----------------+----------+
-- | (130) 555-0289 | (996) 555-8899 | 51       |
-- | (499) 555-9472 | (892) 555-8872 | 36       |
-- | (367) 555-5533 | (375) 555-8161 | 45       |
-- | (499) 555-9472 | (717) 555-1342 | 50       |
-- | (286) 555-6063 | (676) 555-6554 | 43       |
-- | (770) 555-1861 | (725) 555-3243 | 49       |
-- | (031) 555-6622 | (910) 555-3251 | 38       |
-- | (826) 555-1652 | (066) 555-9701 | 55       |
-- | (338) 555-6650 | (704) 555-2131 | 54       |
-- +----------------+----------------+----------+


-- look up for the first flight leaving the following dayy
SELECT
    id,
    destination_airport_id,
    hour,
    minute
FROM flights
WHERE origin_airport_id = (
    SELECT id FROM airports WHERE city = 'Fiftyville'
)
AND day = 29
AND month = 7
AND year = 2025
ORDER BY hour, minute
LIMIT 1;
-- +----+------------------------+------+--------+
-- | id | destination_airport_id | hour | minute |
-- +----+------------------------+------+--------+
-- | 36 | 4                      | 8    | 20     |
-- +----+------------------------+------+--------+


-- find the flight destination
SELECT
    city
FROM airports
WHERE id = (
    SELECT destination_airport_id
    FROM flights
    WHERE origin_airport_id = (
        SELECT id FROM airports WHERE city = 'Fiftyville'
    )
    AND day = 29
    AND month = 7
    AND year = 2025
    ORDER BY hour, minute
    LIMIT 1
);
-- +---------------+
-- |     city      |
-- +---------------+
-- | New York City |
-- +---------------+


-- we can now find the answer to our crime and unveil the identity of the thief and accomplice, and the destination
SELECT
    thief.name        AS thief,
    accomplice.name   AS accomplice,
    destination.city  AS escape_city
FROM people thief
JOIN phone_calls
    ON phone_calls.caller = thief.phone_number
JOIN people accomplice
    ON phone_calls.receiver = accomplice.phone_number
JOIN passengers
    ON passengers.passport_number = thief.passport_number
JOIN flights
    ON passengers.flight_id = flights.id
JOIN airports destination
    ON flights.destination_airport_id = destination.id
WHERE thief.name = 'Bruce'
  AND phone_calls.day = 28
  AND phone_calls.month = 7
  AND phone_calls.year = 2025
  AND phone_calls.duration < 60
  AND flights.id = (
      SELECT id
      FROM flights
      WHERE origin_airport_id = (
          SELECT id FROM airports WHERE city = 'Fiftyville'
      )
      AND day = 29
      AND month = 7
      AND year = 2025
      ORDER BY hour, minute
      LIMIT 1
  );
-- +-------+------------+---------------+
-- | thief | accomplice |  escape_city  |
-- +-------+------------+---------------+
-- | Bruce | Robin      | New York City |
-- +-------+------------+---------------+
