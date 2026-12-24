# Retail Cohort Retention Analysis with SQL

How many new customers come back, when do they return, and which ones matter most? This project answers that with SQL, using two years of orders from a UK online gift retailer (5,852 customers, 36,594 orders).

**Tools:** SQL (CTEs, window functions, cohort analysis), SQLite, Python, Pandas, Matplotlib

## Key findings

| Question | Answer |
|---|---|
| How many customers ever return? | 72.4% ordered more than once, and they brought in 96.7% of revenue |
| How well are new customers retained? | About 21% order in the month after their first order, and about 18% are active 12 months later* |
| When does the second order happen? | 22% of new customers reorder within 30 days, 46% within 90 days and 62% within 180 days |
| When does loyalty form? | 47% order again within 90 days of a first order, rising to 63% after a third and 71% after a fifth |
| How concentrated is revenue? | The top 10% of customers bring in 63.9% of revenue |
| Are valuable customers leaving? | 112 of the top 20% (9.6%) have been quiet for over 180 days. They had spent about £957,000 |

*Averages leave out the December 2009 cohort, for the reason given under Limits.

![Cohort retention](charts/cohort_retention.png)
![Next order probability](charts/next_order_probability.png)
![Revenue concentration](charts/revenue_concentration.png)

## Recommendations

1. Focus follow-up on the first 90 days, when most second orders that ever happen take place.
2. Aim to get new customers to a third order, and test whether an incentive raises long-term retention.
3. Start a win-back campaign with the 112 lapsed high-value customers.
4. Give the top 10% of customers dedicated account care, because losing a few would hurt revenue.

## Limits

- December 2009 is the first month of data, so that cohort mixes new customers with existing ones and looks more loyal than it is.
- Many customers are wholesalers, so order patterns differ from ordinary shoppers.
- Customers with more orders were probably more loyal to begin with. The data does not prove that an extra order causes loyalty.
- About 23% of the raw rows had no customer ID and could not be used.

## Data cleaning

`prepare_data.py` reduces 1,067,371 raw rows to 776,577 by removing exact duplicates, rows with no customer ID, cancellations, zero or negative values, and postage or fee lines. It then groups them into one row per order in `data/orders.csv`.

## Run it

```bash
pip install -r requirements.txt
python analyze.py
```

To rebuild `orders.csv`, download the raw file and run `python prepare_data.py path/to/online_retail_II.csv`. The raw file is about 95 MB, so it is not in this repository.

## Credits

Data: D. Chen, [Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii), UCI Machine Learning Repository, CC BY 4.0. Cleaned and grouped by order for this project.

Code and write-up developed with AI assistance (Claude).
