create database AMCs;
use AMCs
select * from IndsutryAUMs
create table IndsutryAUMs(
[Year] int,
[Month] varchar(max),
sector varchar(max),
AMC varchar(max),
[Fund Name] varchar(max),
Category varchar(max),
[Inception Date] date,
AUMs decimal(10,3)
);



create FUNCTION dbo.IndustryReport ( @CYDate VARCHAR(10),  @InitialDate VARCHAR(10), @FinalDate VARCHAR(10) )
RETURNS TABLE
AS RETURN (
    WITH RawData AS (SELECT AMC,
                      SUM(CASE WHEN FORMAT(DATEFROMPARTS([year], MONTH([month] + ' 1 2000'), 1), 'MMM-yy') = @CYDate 
                     THEN [AUMs] ELSE 0 END) / 1000.0 AS [Jan-25],

            SUM(CASE WHEN FORMAT(DATEFROMPARTS([year], MONTH([month] + ' 1 2000'), 1), 'MMM-yy') = @InitialDate 
                     THEN [AUMs] ELSE 0 END) / 1000.0 AS [Dec-25],

            SUM(CASE WHEN FORMAT(DATEFROMPARTS([year], MONTH([month] + ' 1 2000'), 1), 'MMM-yy') = @FinalDate 
                     THEN [AUMs] ELSE 0 END) / 1000.0 AS [Jan-26],
            
            SUM([AUMs]) AS TotalAUMs FROM IndsutryAUMs  WHERE AMC IS NOT NULL GROUP BY AMC )
    SELECT  RANK() OVER (ORDER BY [Jan-26] DESC) AS [Ranking],AMC,[Jan-25],[Dec-25],[Jan-26],

        FORMAT(1.0 * TotalAUMs / NULLIF(SUM(TotalAUMs) OVER(), 0), 'P2') AS [Market Share],

        FORMAT((1.0 * [Jan-26] / NULLIF([Dec-25], 0)) - 1, 'P2') AS [MoM Growth],
    
        FORMAT((1.0 * [Jan-26] / NULLIF([Jan-25], 0)) - 1, 'P2') AS [CY Growth] FROM RawData);

SELECT * FROM dbo.IndustryReport('Jan-25','dec-25', 'Jan-26') where AMC <> 'EFU'
ORDER BY [Jan-26] DESC;


CREATE  FUNCTION dbo.IslamicIndustryReport (  @CYDate VARCHAR(10),  @InitialDate VARCHAR(10),  @FinalDate VARCHAR(10) )
RETURNS TABLE
AS RETURN (
    WITH IslamicData AS ( SELECT  AMC, [AUMs],
            FORMAT(DATEFROMPARTS([year], MONTH([month] + ' 1 2000'), 1), 'MMM-yy') AS DatePeriod FROM IndsutryAUMs   
        WHERE AMC IS NOT NULL AND ([Category] LIKE '%shariah%' OR [Fund Name] LIKE '%islamic%')
    ),
    AggregatedData AS ( SELECT  AMC,
            SUM(CASE WHEN DatePeriod = @CYDate THEN [AUMs] ELSE 0 END) / 1000.0 AS [Jan-25],
            SUM(CASE WHEN DatePeriod = @InitialDate THEN [AUMs] ELSE 0 END) / 1000.0 AS [Dec-25],
            SUM(CASE WHEN DatePeriod = @FinalDate THEN [AUMs] ELSE 0 END) / 1000.0 AS [Jan-26]
        FROM IslamicData GROUP BY AMC )
    SELECT 
        RANK() OVER (ORDER BY [Jan-26] DESC) AS [Ranking],AMC,[Jan-25],[Dec-25],[Jan-26],
        FORMAT([Jan-26] / NULLIF(SUM([Jan-26]) OVER(), 0), 'P2') AS [Market Share],
        FORMAT(([Jan-26] / NULLIF([Dec-25], 0)) - 1, 'P2') AS [MoM Growth],
        FORMAT(([Jan-26] / NULLIF([Jan-25], 0)) - 1, 'P2') AS [CY Growth] FROM AggregatedData);

SELECT * FROM  dbo.IslamicIndustryReport ('Jan-25','dec-25', 'Jan-26')
where AMC <> 'EFU';


CREATE  FUNCTION dbo.CategoryReport ( 
    @CYDate VARCHAR(10), 
    @InitialDate VARCHAR(10), 
    @FinalDate VARCHAR(10) 
)
RETURNS TABLE
AS RETURN (
    WITH RawData AS (
        SELECT 
            [Category],
            -- Divide by 1000.0 to convert to Billions
            SUM(CASE WHEN FORMAT(DATEFROMPARTS([year], MONTH([month] + ' 1 2000'), 1), 'MMM-yy') = @CYDate 
                     THEN [AUMs] ELSE 0 END) / 1000.0 AS [Jan-25],

            SUM(CASE WHEN FORMAT(DATEFROMPARTS([year], MONTH([month] + ' 1 2000'), 1), 'MMM-yy') = @InitialDate 
                     THEN [AUMs] ELSE 0 END) / 1000.0 AS [Dec-25],

            SUM(CASE WHEN FORMAT(DATEFROMPARTS([year], MONTH([month] + ' 1 2000'), 1), 'MMM-yy') = @FinalDate 
                     THEN [AUMs] ELSE 0 END) / 1000.0 AS [Jan-26]
        FROM IndsutryAUMs 
        WHERE [Category] IS NOT NULL 
        GROUP BY [Category]
    )
    SELECT 
        [Category],
        [Jan-25],
        [Dec-25],
        [Jan-26],

        FORMAT([Jan-26] / NULLIF(SUM([Jan-26]) OVER(), 0), 'P2') AS [Market Share],

        FORMAT(([Jan-26] / NULLIF([Dec-25], 0)) - 1, 'P2') AS [MoM Growth],
    
        FORMAT(([Jan-26] / NULLIF([Jan-25], 0)) - 1, 'P2') AS [CY Growth]
    FROM RawData
);

SELECT * FROM   dbo.CategoryReport ('Jan-25','dec-25', 'Jan-26') ORDER BY [Jan-26] DESC;