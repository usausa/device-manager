SELECT
    COUNT(*)
FROM
    ErrorReport
/*% if (IsNotEmpty(deviceId)) { */
WHERE
    DeviceId = /*@ deviceId */''
/*% } */