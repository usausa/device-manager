SELECT
    *
FROM
    Message
/*% if (IsNotEmpty(deviceId)) { */
WHERE
    DeviceId = /*@ deviceId */''
/*% } */
ORDER BY
    MessageId DESC
LIMIT
    /*@ size */20
OFFSET
    /*@ offset */0