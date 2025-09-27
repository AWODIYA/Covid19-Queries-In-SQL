SELECT *
FROM CovidDeaths
WHERE continent IS NOT NULL
  AND LTRIM(RTRIM(continent)) <> '';

--select *
--from CovidVaccinations
--order by 3,4


-- Select the data we need to use
Select Location, date, total_cases, new_cases, total_deaths, population
from CovidDeaths


Order by 1,2

-- Checking Total cases against vs Total Deaths
Select Location, date, total_cases,  total_deaths,
(total_deaths/total_cases) * 100
from CovidDeaths
Order by 1,2

EXEC sp_help 'CovidDeaths';


-- Change total_cases to FLOAT
ALTER TABLE CovidDeaths
ALTER COLUMN total_cases float;

-- Change total_deaths to FLOAT
ALTER TABLE CovidDeaths
ALTER COLUMN total_deaths float;

ALTER TABLE CovidDeaths
ALTER COLUMN new_cases float;

ALTER TABLE CovidDeaths
ALTER COLUMN new_deaths float;

ALTER TABLE CovidDeaths
ALTER COLUMN new_cases_smoothed float;


ALTER TABLE CovidDeaths
ALTER COLUMN population float;

-- Checking Total cases against vs Total Deaths
-- The likelihood of dying if you contract covid in your country
Select Location, date, total_cases,  total_deaths,
(total_deaths/ NULLIF(total_cases, 0)) * 100 as DeathPercentage
from CovidDeaths
Where location like '%states%'


--  A look at the total cases vs population
-- Looking at the percentage of people that has contracted covid in Nigeria
Select Location, date,population, total_cases,
(total_cases/ NULLIF(population, 0)) * 100 as CasePercentage
from CovidDeaths
Where location like '%Nigeria%'

-- Observing Country with highest infection rate compared to population

Select Location,population, MAX(total_cases) as HighestInfectionCount,
MAX((total_cases/ NULLIF(population, 0))) * 100 as CasePercentage
from CovidDeaths
Group by location, population
--Where location like '%Nigeria%'
order by  CasePercentage desc

-- Showing the Countreis with highest death count per population

Select Location,population, MAX(total_deaths) as TotalDeathCount,
MAX((total_deaths/ NULLIF(population, 0))) * 100 as MaxDeathPercentage
from CovidDeaths
WHERE continent IS NOT NULL
  AND LTRIM(RTRIM(continent)) <> ''
Group by location, population
--Where location like '%Nigeria%'
order by  MaxDeathPercentage desc


-- Grouping by Continent

Select continent, MAX(total_deaths) as TotalDeathCount,
MAX((total_deaths/ NULLIF(population, 0))) * 100 as MaxDeathPercentage
from CovidDeaths
WHERE continent IS NOT NULL
  AND LTRIM(RTRIM(continent)) <> ''
Group by continent
--Where location like '%Nigeria%'
order by  MaxDeathPercentage desc


-- GLOBAL NUMBERS of cases per day

Select  sum(new_cases) as total_cases, sum(new_deaths) as 
total_deaths,
(sum(new_deaths)/ NULLIF(sum(new_cases), 0) ) * 100 as DeathPercentage
from CovidDeaths
--Where location like '%states%'
where TRIM(continent) <> ''
--group by date
order by 1,2


ALTER TABLE CovidVaccinations
ALTER COLUMN date date



---- We are quering total population against the vaccine administered
--Select dea.continent, dea.location, dea.date, 
--dea.population, vac.new_vaccinations,
--sum(cast(vac.new_vaccinations as int)) 
--OVER(partition by dea.location Order by dea.location, dea.date) as
--RollingPeopleVacinated
----, (RollingPeopleVacinated/dea.population) * 100
--FROM CovidDeaths as dea
--JOIN CovidVaccinations as vac
--   ON dea.location = vac.location
--   and dea.date = vac.date
--where TRIM(dea.continent) <> ''
--order by 2,3

--USING CTE

WITH PopsVaccs  (
   continent, Location, Date, population,
   new_vaccinations,
   RollingPeopleVacinated

) 
as (
-- We are quering total population against the vaccine administered
Select dea.continent, dea.location, dea.date, 
dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int)) 
OVER(partition by dea.location Order by dea.location, dea.date) as
RollingPeopleVacinated
--, (RollingPeopleVacinated/dea.population) * 100
FROM CovidDeaths as dea
JOIN CovidVaccinations as vac
   ON dea.location = vac.location
   and dea.date = vac.date
where TRIM(dea.continent) <> ''
--order by 2,3
)

select *,  (RollingPeopleVacinated/NULLIF(population, 0)) * 100 as new_column
FROM PopsVaccs

 
 -- Temp Tables
 DROP TABLE IF exists #PercentPopulationVaccinated

 CREATE TABLE #PercentPopulationVaccinated
 (
 continent nvarchar(200),
 location nvarchar(200),
 date date,
 population float,
 new_vaccination float,
 RollingPeopleVacinated float
 )



 Insert into  #PercentPopulationVaccinated

Select dea.continent, dea.location, dea.date, 
dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int)) 
OVER(partition by dea.location Order by dea.location, dea.date) as
RollingPeopleVacinated
--, (RollingPeopleVacinated/dea.population) * 100
FROM CovidDeaths as dea
JOIN CovidVaccinations as vac
   ON dea.location = vac.location
   and dea.date = vac.date
--where TRIM(dea.continent) <> ''
--order by 2,3

select *,  (RollingPeopleVacinated/NULLIF(population, 0)) * 100 as new_column
FROM #PercentPopulationVaccinated


-- Creating View to store data for visualization

Create view PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, 
dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int)) 
OVER(partition by dea.location Order by dea.location, dea.date) as
RollingPeopleVacinated
--, (RollingPeopleVacinated/dea.population) * 100
FROM CovidDeaths as dea
JOIN CovidVaccinations as vac
   ON dea.location = vac.location
   and dea.date = vac.date
where TRIM(dea.continent) <> ''
--order by 2,3

Create view HighestContinentDeathPercent as

Select continent, MAX(total_deaths) as TotalDeathCount,
MAX((total_deaths/ NULLIF(population, 0))) * 100 as MaxDeathPercentage
from CovidDeaths
WHERE continent IS NOT NULL
  AND LTRIM(RTRIM(continent)) <> ''
Group by continent
--Where location like '%Nigeria%'
--order by  MaxDeathPercentage desc