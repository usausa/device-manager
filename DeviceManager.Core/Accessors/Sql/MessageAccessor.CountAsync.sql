SELECT
    COUNT(*)
FROM
    Message
/*% if (IsNotEmpty(deviceId)) { */
WHERE
    DeviceId = /*@ deviceId */''
/*% } */