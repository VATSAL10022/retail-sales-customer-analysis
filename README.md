# 🛒 Retail Sales & Customer Analysis

End-to-end analysis of **~1 million transactions** from a UK online gift retailer (2009–2011): data cleaning in Python, business questions answered in **SQL**, customer segmentation (**RFM**) and **cohort retention**, with findings presented in a **Power BI** dashboard and turned into business recommendations.

![Dashboard overview](images/dashboard_overview.png)

## 🎯 Business problem
The retailer's management wants to know:
1. How is revenue trending, and how seasonal is the business?
2. Which products and countries drive revenue?
3. Who are the most valuable customers, and who is about to churn?
4. How well does the business keep customers after their first order?

## 📦 Data
- **Source:** [UCI Machine Learning Repository: Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) (CC BY 4.0)
- **Raw size:** ~1.07M rows, 8 columns (invoice, product, quantity, date, price, customer, country)
- **Cleaning** (`src/clean_data.py`): removed duplicates, cancelled invoices, returns, zero-price rows, postage/fee codes and rows without a customer ID. Every removal is logged in [`outputs/data_quality_report.md`](outputs/data_quality_report.md).

## 🛠️ Approach
| Step | What | File |
|---|---|---|
| 1 | Download raw data | `src/download_data.py` |
| 2 | Clean, add revenue/month fields, load to SQLite | `src/clean_data.py` |
| 3 | Answer 9 business questions in SQL (CTEs, window functions, NTILE, LAG, cohorts) | `sql/*.sql` |
| 4 | Export results for the dashboard | `src/run_sql.py` → `outputs/*.csv` |
| 5 | Build a 3-page Power BI dashboard | `dashboard/retail_dashboard.pbix` |

## 💡 Key insights
<!-- Fill these in from your outputs/*.csv. Use real numbers: they are what recruiters read. -->
1. **Seasonality:** revenue peaks in **[month]** at **£[x]**, about **[x]×** the average month, driven by Q4 gift buying.
2. **Product concentration:** the top **[x]%** of products generate **[x]%** of revenue.
3. **Market dependence:** the UK contributes **[x]%** of revenue. The next biggest markets are **[country]** and **[country]**.
4. **Customer value:** **Champions** are **[x]%** of customers but **[x]%** of revenue. **At Risk** customers hold **£[x]** of historic revenue.
5. **Retention:** only **[x]%** of new customers return the next month. Retention is highest for the **[month]** cohort.

## ✅ Recommendations
<!-- One action per insight, with who would do it and how to measure it. -->
1. **[e.g. Win-back campaign for At Risk customers]:** [what to do] → measure by [KPI].
2. **[e.g. Stock and marketing plan for Q4 from September]:** ...
3. **[e.g. Second-order incentive for new customers within 30 days]:** ...

## 📊 Dashboard
| Page | Shows |
|---|---|
| Sales overview | KPI cards, monthly revenue trend, MoM growth, top products, country map |
| Customers | RFM segment sizes and value, segment table, repeat vs one-time |
| Retention | Cohort retention heatmap, orders by weekday/hour |

## ▶️ How to run
```bash
pip install -r requirements.txt
python src/download_data.py     # ~45 MB download
python src/clean_data.py        # builds data/processed/retail.db
python src/run_sql.py           # runs all SQL, writes outputs/*.csv
```
Open `dashboard/retail_dashboard.pbix` in Power BI Desktop and click **Refresh**.

## 🧰 Tools
Python (Pandas) · SQL (SQLite) · Power BI · Git
