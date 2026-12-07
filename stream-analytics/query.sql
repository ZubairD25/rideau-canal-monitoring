WITH AggregatedData AS
(
    SELECT
        CONCAT(location, '-', CAST(System.Timestamp() AS nvarchar(max))) AS id,
        location,
        System.Timestamp() AS timestamp,

        AVG(iceThickness) AS avgIceThickness,
        MIN(iceThickness) AS minIceThickness,
        MAX(iceThickness) AS maxIceThickness,

        AVG(surfaceTemperature) AS avgSurfaceTemp,
        MIN(surfaceTemperature) AS minSurfaceTemp,
        MAX(surfaceTemperature) AS maxSurfaceTemp,

        MAX(snowAccumulation) AS maxSnowAccumulation,
        AVG(externalTemperature) AS avgExternalTemp,
        COUNT(*) AS readingCount,

        CASE
            WHEN MIN(iceThickness) >= 30
                AND MAX(surfaceTemperature) <= -2
                THEN 'Safe'
            WHEN MIN(iceThickness) >= 25
                AND MAX(surfaceTemperature) <= 0
                THEN 'Caution'
            ELSE 'Unsafe'
        END AS safetyStatus

    FROM [sensor-input]
    TIMESTAMP BY timestamp
    GROUP BY location, TumblingWindow(minute, 5)
)

SELECT *
INTO [cosmos-output]
FROM AggregatedData

SELECT *
INTO [blob-output]
FROM AggregatedData