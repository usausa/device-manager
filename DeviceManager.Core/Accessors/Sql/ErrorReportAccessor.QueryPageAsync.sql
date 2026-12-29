SELECT
    *
FROM
    ErrorReport
/*% if (IsNotEmpty(deviceId)) { */
WHERE
    DeviceId = /*@ deviceId */''
/*% } */
ORDER BY
    ReportId DESC
LIMIT
    /*@ size */20
OFFSET
    /*@ offset */0