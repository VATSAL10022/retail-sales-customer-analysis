# 🛒 Retail Sales & Customer Analysis

End-to-end analysis of **~1 million transactions** from a UK online gift retailer (Dec 2009 – Dec 2011). The data is cleaned in Python, 9 business questions are answered in **SQL**, customers are segmented with **RFM** and tracked with **cohort retention**, and the findings are presented in a 3-page **Power BI** dashboard with business recommendations.

![Sales overview](images/01_sales_overview.png)

## 📌 Headline numbers
| Revenue | Orders | Customers | Avg order value | Revenue per customer |
|---|---|---|---|---|
| **£16.56M** | **36,414** | **5,839** | **£454.83** | **£2,836** |

## 🎯 Business problem
The retailer's management wants to know:
1. How is revenue trending, and how seasonal is the business?
2. Which products and countries drive revenue?
3. Who are the most valuable customers, and who is about to churn?
4. How well does the business keep customers after their first order?

## 📦 Data
- **Source:** [UCI Machine Learning Repository: Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) (CC BY 4.0)
- **Raw size:** ~1.07M rows, 8 columns (invoice, product, quantity, date, price, customer, country)
- **Cleaning** (`src/clean_data.py`) removes:
  - duplicates
  - purchases that were later reversed by a cancellation (matched one-to-one on customer, product and quantity)
  - the cancellation rows themselves
  - zero-price rows and postage/fee codes
  - rows without a customer ID

  This leaves **771,751 clean rows**. Every removal is logged in [`outputs/data_quality_report.md`](outputs/data_quality_report.md).

## 🛠️ Approach
| Step | What | File |
|---|---|---|
| 1 | Download raw data | `src/download_data.py` |
| 2 | Clean, add revenue/month fields, load to SQLite | `src/clean_data.py` |
| 3 | Answer 9 business questions in SQL (CTEs, window functions, NTILE, LAG, cohorts) | `sql/*.sql` |
| 4 | Export results for the dashboard | `src/run_sql.py` → `outputs/*.csv` |
| 5 | Build a 3-page Power BI dashboard | `dashboard/retail_dashboard.pbix` |

## 💡 Key insights
1. **Seasonality and flat growth**
   - Revenue peaks every **November** at about **£1.13M**, roughly **1.7×** the average month. This is driven by Q4 gift buying.
   - Year-on-year revenue is flat: **£8.20M** (Dec 2009–Nov 2010) vs **£8.02M** (Dec 2010–Nov 2011), which is **-2.2%**.
   - Dec 2011 is a partial month (data ends 9 Dec), so it is excluded from trend comparisons.
2. **Product concentration (Pareto)**
   - The top **21.9%** of products (1,010 of 4,611) generate **80%** of revenue, and the top 6.2% generate half of it.
   - The bottom half of the catalogue brings only **4.5%** of revenue, and 696 products earned under £100.
3. **Market dependence**
   - The **UK** brings **83.5%** of revenue.
   - International customers are fewer but spend about **2×** more each (**£5,339** vs **£2,595**).
   - **EIRE** (3 customers, £580K) and the **Netherlands** (22 customers, £2,557 average order) are high-value wholesale accounts.
4. **Customer value (RFM)**
   - **Champions** are **25%** of customers but bring **71%** of revenue.
   - **At Risk** customers (814 of them) spent **£1.58M** but have not ordered for about a year (367 days on average).
   - **40%** of customers (Needs Attention, Lost and New) bring only **5%** of revenue.
   - Repeat customers are 72% of the base and bring **96.7%** of revenue.
5. **Retention**
   - Only about **20%** of new customers return the next month, and about **17%** are still buying after 12 months.
   - The Dec 2009 cohort retains 35–50%, but it holds customers who were already buying before the data starts.
6. **Buying pattern**
   - **79%** of orders arrive between 10am and 4pm on weekdays, Thursday is the biggest day, and Saturday is almost empty.
   - This points to **B2B/wholesale** buyers rather than consumers.

## ✅ Recommendations
1. **Win back At Risk customers**
   - Run a personalised win-back email and offer for the 814 At Risk customers.
   - Winning back just 10% would add about **£79K a year**.
   - Measure by the reactivation rate within 90 days.
2. **Fix the first 30 days**
   - Give new customers a second-order incentive within 30 days of their first purchase.
   - Measure by month-1 retention (now ~20%).
3. **Protect Champions**
   - Offer a loyalty/VIP tier (early access to Q4 stock, account manager) to the 1,472 Champions who bring 71% of revenue.
   - Measure by Champion churn.
4. **Plan Q4 from September**
   - Build stock and marketing for the top 20% of products ahead of the November peak.
   - Review the long tail of products that earn under £100.
5. **Time campaigns for business hours**
   - Send emails and promotions on weekday mornings, when wholesale buyers place orders.
   - Grow the high-value international wholesale accounts beyond the UK.

## 📊 Dashboard
| Page | Shows |
|---|---|
| Sales overview | KPI cards, monthly revenue trend, top 10 products, top 5 countries |
| Customers (RFM) | Share of customers vs share of revenue by segment, segment table, key insights |
| Retention | Cohort retention heatmap, orders by weekday × hour heatmap, key insights |

<details>
<summary>More dashboard pages</summary>

![Customers RFM](images/02_customers_rfm.png)
![Retention](images/03_retention.png)

</details>

## ▶️ How to run
```bash
pip install -r requirements.txt
python src/download_data.py     # ~45 MB download
python src/clean_data.py        # builds data/processed/retail.db
python src/run_sql.py           # runs all SQL, writes outputs/*.csv
```
Then open `dashboard/retail_dashboard.pbix` in Power BI Desktop. If your folder is different, update the CSV paths in **Transform data → Data source settings**, then click **Refresh**.

## 🧰 Tools
Python (Pandas) · SQL (SQLite: CTEs, window functions) · Power BI (DAX, conditional formatting) · Git/GitHub
