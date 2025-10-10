#  COVID-19 Data Exploration using SQL
---

## Table of Contents
- [Project Overview](#project-overview)
- [Project Problem](#project-problem)
- [Project Objective](#project-objective)
- [Process Taken](#process-taken)
- [Tools Used](#tools-used)
- [EDA Questions Answered](#eda-questions-answered)
- [Key Insights](#key-insights)
- [Created Views](#created-views)
- [How to Use](#how-to-use)
- [Sample Queries](#sample-queries)

---

##  Project Overview  
This project explores **global COVID-19 data** using SQL. It focuses on analyzing infection rates, death percentages, and vaccination progress across countries and continents.  
The aim is to uncover meaningful patterns using aggregate functions, joins, CTEs, and SQL views for visualization-ready insights.

---

##  Project Problem  
COVID-19 affected countries differently — this analysis aims to **quantify the impact** by comparing infection and death rates relative to population size and vaccination progress globally.

---

## Project Objective  
- Determine death percentage relative to total cases.  
- Identify countries with the highest infection and death rates.  
- Compute global daily trends in cases and deaths.  
- Analyze vaccination progress as a percentage of population.  
- Store reusable data using SQL views for visualization dashboards.

---

##  Process Taken  
1. Cleaned dataset by removing null and blank continent values.  
2. Altered column data types for numeric accuracy (FLOAT).  
3. Used aggregate queries to compute infection and death percentages.  
4. Created **CTEs** and **Temporary Tables** for cumulative vaccination tracking.  
5. Designed **Views** for easy integration with BI tools like Tableau or Power BI.
   - Sample Code:
     ```SQL
     -- Changing the data type of new_deaths to float
     ALTER TABLE CovidDeaths
     ALTER COLUMN new_deaths float;
     
     -- Showing the Countreis with highest death count per population
     Select Location,population, MAX(total_deaths) as TotalDeathCount,
     MAX((total_deaths/ NULLIF(population, 0))) * 100 as MaxDeathPercentage
     from CovidDeaths
     WHERE continent IS NOT NULL
     AND LTRIM(RTRIM(continent)) <> ''
     Group by location, population
     --Where location like '%Nigeria%'
     order by  MaxDeathPercentage desc
     
     -- Creating Views
     Create view HighestContinentDeathPercent as
     Select continent, MAX(total_deaths) as TotalDeathCount,
     MAX((total_deaths/ NULLIF(population, 0))) * 100 as MaxDeathPercentage
     from CovidDeaths
     WHERE continent IS NOT NULL
     AND LTRIM(RTRIM(continent)) <> ''
     Group by continent

---

##  Tools Used  
| Tool | Purpose |
|------|----------|
| **SQL Server Management Studio (SSMS)** | Query execution and analysis |
| **Microsoft SQL Server** | Database management |
| **COVID-19 Dataset** | Source data (Deaths & Vaccinations) |

---

##  EDA Questions Answered  
- What is the death rate by country and continent?  
- Which countries have the highest infection rate relative to population?  
- What are the global daily death and infection trends?  
- What percentage of each country’s population is vaccinated?

---

##  Key Insights  
- Countries like the **United States** recorded high infection rates but moderate death ratios.  
- Some smaller nations showed disproportionately high infection percentages due to small populations.  
- Global death percentages declined as vaccination rates increased.  
- SQL CTEs and views simplified monitoring of vaccine rollout progress.

---


## How to Use  
1. Import the `CovidDeaths` and `CovidVaccinations` tables into SQL Server.  
2. Run the provided SQL script step-by-step.  
3. Execute the following views for visualization:  
   ```sql
   SELECT * FROM PercentPopulationVaccinated;
   SELECT * FROM HighestContinentDeathPercent;
