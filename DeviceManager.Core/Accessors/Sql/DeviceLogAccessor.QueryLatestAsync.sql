SELECT
    *
FROM
    DeviceLog
WHERE
    (Level >= /*@ minLevel */0)
/*% if (IsNotEmpty(deviceId)) { */
    AND (DeviceId = /*@ deviceId */'')
/*% } */
ORDER BY
    LogId DESC
LIMIT
    /*@ take */100