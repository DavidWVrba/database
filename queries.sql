-- 1. Find one-stop routes using a common clock for the demo flight times.
-- Use scheduled times and assume an earlier arrival clock time means next day.
WITH scheduled_legs AS (
    SELECT instance.flightInstanceID AS instance_id,
           schedule.origin, schedule.destination,
           instance.departureDate + schedule.schDeptTime AS departs_at,
           instance.departureDate + schedule.schArrivalTime
               + CASE WHEN schedule.schArrivalTime < schedule.schDeptTime
                      THEN INTERVAL '1 day' ELSE INTERVAL '0 days' END AS arrives_at
    FROM FlightInstance AS instance
    JOIN FlightSchedule AS schedule ON schedule.flightNo = instance.flightNo
    WHERE instance.status <> 'Cancelled'
)
SELECT first_leg.origin,
       first_leg.destination AS connection,
       second_leg.destination,
       first_leg.instance_id AS first_flight,
       second_leg.instance_id AS second_flight,
       second_leg.departs_at - first_leg.arrives_at AS layover
FROM scheduled_legs AS first_leg
JOIN scheduled_legs AS second_leg ON second_leg.origin = first_leg.destination
WHERE second_leg.departs_at - first_leg.arrives_at
      BETWEEN INTERVAL '45 minutes' AND INTERVAL '4 hours'
  AND second_leg.destination <> first_leg.origin
  AND second_leg.instance_id <> first_leg.instance_id
ORDER BY first_leg.departs_at, first_flight, second_flight
LIMIT 10;

-- 2. Rank airports by arrivals plus departures over the previous seven days.
SELECT airport_code, airport_name, departures, arrivals, total_movements
FROM airportTrafficLastWeek
ORDER BY total_movements DESC, airport_code
LIMIT 10;

-- 3. Read the incident reports linked to one sample flight instance.
SELECT report.incidentID AS incident_id, instance.flightInstanceID AS flight_instance_id,
       schedule.origin, schedule.destination, report.reportTime AS report_time,
       report.incidentType AS incident_type, report.description
FROM IncidentReport AS report
JOIN FlightInstance AS instance ON instance.flightInstanceID = report.flightInstanceID
JOIN FlightSchedule AS schedule ON schedule.flightNo = instance.flightNo
WHERE instance.flightInstanceID = 90722
ORDER BY report.reportTime, report.incidentID;
