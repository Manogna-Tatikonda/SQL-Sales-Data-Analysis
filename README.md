### \# Sales Data Analysis Using PostgreSQL



#### \## Project Overview



This project focuses on analyzing online retail sales data using PostgreSQL. The dataset contains transaction records from a UK-based online retail business.



The project involves exploring the dataset, identifying data quality issues, preparing structured tables, validating the data, and performing SQL-based business analysis to understand sales performance, customer purchasing behavior, product performance, and country-wise sales trends.



#### \## Project Objectives



\- Explore and understand the online retail sales dataset.

\- Identify missing values, duplicate records, and data inconsistencies.

\- Clean and prepare the data for analysis.

\- Create structured relational tables using PostgreSQL.

\- Validate data integrity using primary keys and foreign keys.

\- Analyze sales performance across products, customers, countries, and time periods.

\- Generate meaningful business insights using SQL queries.



#### \## Dataset Overview



\- \*\*Dataset Name:\*\* Online Retail Dataset

\- \*\*Original Source:\*\* UCI Machine Learning Repository

\- \*\*Downloaded From:\*\* Kaggle

\- \*\*Business Type:\*\* UK-based online retail business

\- \*\*Time Period:\*\* December 1, 2010 – December 9, 2011

\- \*\*Original Records:\*\* 541,909 rows

\- \*\*Number of Columns:\*\* 8

\- \*\*Currency:\*\* British Pound Sterling (GBP)



#### \## Dataset Columns



| Column Name | Description |

|---|---|

| InvoiceNo | Invoice number identifying a transaction |

| StockCode | Product or item identification code |

| Description | Product description |

| Quantity | Number of items purchased or returned |

| InvoiceDate | Date and time of the transaction |

| UnitPrice | Price per item |

| CustomerID | Unique customer identification number |

| Country | Country where the customer is located |



#### \## Data Source



The dataset used in this project is the Online Retail Dataset, originally published in the UCI Machine Learning Repository. A copy of the dataset was downloaded from Kaggle for this project.



\- \*\*Original Source:\*\* \[UCI Machine Learning Repository – Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail)

\- \*\*Downloaded From:\*\* Kaggle



#### \## Tools \& Technologies



\- \*\*Database:\*\* PostgreSQL

\- \*\*Query Language:\*\* SQL

\- \*\*Database Management Tool:\*\* pgAdmin 4

\- \*\*Documentation:\*\* GitHub README (Markdown)

\- \*\*Dataset Format:\*\* CSV



#### \## Project Workflow



1\. \*\*Data Exploration:\*\* Explored the raw dataset to understand its structure, columns, and data quality.

2\. \*\*Data Import:\*\* Imported the CSV dataset into PostgreSQL as a raw staging table.

3\. \*\*Data Quality Checks:\*\* Identified missing values, duplicate records, and data inconsistencies.

4\. \*\*Data Cleaning:\*\* Investigated missing values, duplicate records, and other data quality issues.

5\. \*\*Table Creation:\*\* Created four relational tables: customers, products, orders, and order\_items.

6\. \*\*Data Insertion:\*\* Inserted the prepared data into the final tables.

7\. \*\*Data Validation:\*\* Checked primary keys, foreign keys, missing values, and duplicate records.

8\. \*\*Business Analysis:\*\* Performed SQL queries to analyze sales, customers, products, countries, and trends over time.



#### \## Database Schema



The project uses four relational tables to organize the online retail data:



1\. \*\***customers**:\*\* Stores unique customer IDs.

2\. \*\***products**:\*\* Stores product codes and descriptions.

3\. \*\***orders**:\*\* Stores invoice details, invoice dates, customer IDs, and countries.

4\. \*\***order\_items**:\*\* Stores product-level transaction details, including quantity and unit price.



These tables are connected using primary keys and foreign keys to maintain relationships and data integrity.



#### \## SQL Files Overview



The project contains the following SQL files, organized according to the different stages of the analysis:



| SQL File | Description |

|---|---|

| `02\_create\_all\_tables.sql` | Creates the raw staging table for importing the dataset. |

| `03\_data\_import\_checks\_1.sql` | Performs initial data import checks and explores data quality. |

| `04\_data\_import\_checks\_2.sql` | Performs additional data quality checks and investigates inconsistencies. |

| `05\_data\_cleaning\_1.sql` | Analyzes exact duplicate records. |

| `06\_data\_cleaning\_2.sql` | Performs additional data cleaning checks. |

| `07\_create\_final\_tables.sql` | Creates the four final relational tables. |

| `08\_insert\_final\_data.sql` | Inserts data into the final tables and validates the results. |

| `09\_business\_analysis.sql` | Contains SQL queries for business analysis. |

#### 

#### \## Data Cleaning \& Validation



Data quality checks were performed on the raw dataset to identify missing values, duplicate records, and inconsistencies before organizing the data into relational tables.



#### \### Data Quality Findings



\- \*\*Missing Values:\*\* Identified 1,454 missing values in Description and 135,080 missing values in CustomerID.

\- \*\*Duplicate Records:\*\* Identified 5,268 additional rows resulting from exact duplicate records.

\- \*\*Negative Quantities:\*\* Identified 10,624 records with negative quantities.

\- \*\*Zero Unit Prices:\*\* Identified 2,515 records with a unit price of zero.

\- \*\*Negative Unit Prices:\*\* Identified 2 records with negative unit prices.



#### \### Data Validation



\- Verified record counts in the final relational tables.

\- Checked primary key uniqueness.

\- Validated foreign key relationships between tables.

\- Investigated missing customer IDs and product descriptions.

\- Examined repeated invoice and product combinations.



#### \## Business Analysis \& Key Findings



SQL queries were used to analyze sales performance, customer purchasing behavior, product performance, country-wise sales, and trends over time.



#### \### Key Findings



\- \*\*Total Orders:\*\* 25,900 orders were identified.

\- \*\*Total Customers:\*\* 4,372 unique customers were identified.

\- \*\*Total Products:\*\* 4,070 unique product codes were identified.

\- \*\*Countries:\*\* The dataset covers 38 countries.

\- \*\*Monthly Order Trend:\*\* November 2011 recorded the highest number of orders, with 3,462 orders.

\- \*\*Customer Analysis:\*\* Identified top customers based on spending, order count, and purchasing quantity.

\- \*\*Product Analysis:\*\* Identified top-performing products based on revenue, quantity, and number of orders.

\- \*\*Country Analysis:\*\* Compared sales performance and customer activity across countries.



#### \## How to Run the Project



Follow these steps to run the project:



1\. Install PostgreSQL and pgAdmin 4.

2\. Create a database named `Sales\_Analysis`.

3\. Open pgAdmin 4 and connect to the `Sales\_Analysis` database.

4\. Create the raw staging table by executing `02\_create\_all\_tables.sql`.

5\. Import the Online Retail CSV dataset into the `raw\_online\_retail` table.

6\. Execute the data import check and data cleaning SQL files in sequence.

7\. Execute `07\_create\_final\_tables.sql` to create the four relational tables.

8\. Execute `08\_insert\_final\_data.sql` to populate the final tables and perform validation checks.

9\. Execute `09\_business\_analysis.sql` to explore business questions and analyze sales performance.



\*\*Note:\*\* Execute the data insertion statements only once on a fresh set of final tables to avoid duplicate insertion errors.



#### \## Conclusion



This project provided practical experience in using PostgreSQL to explore, clean, validate, and analyze retail transaction data.



Through this project, I strengthened my SQL skills, gained experience working with relational databases, and learned how to investigate data quality issues and derive meaningful business insights from real-world datasets.



The analysis helped me understand sales performance, customer purchasing behavior, product trends, and country-wise business performance.





