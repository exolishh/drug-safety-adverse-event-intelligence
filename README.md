# Drug Safety & Adverse Event Intelligence Platform

Pharmaceutical companies rely on clinical trials and formal 
reporting systems to monitor drug safety. But patients are 
already talking — in reviews, forums, and feedback forms — 
often before formal signals emerge.

This project analyzes 215,063 real patient drug reviews to 
identify which medications carry the highest adverse event 
burden, which conditions have the worst patient experiences, 
and whether patient language alone can flag potential safety 
concerns automatically.

Short answer: it can. AUC 0.911 using text features only.

---

## The Problem
Can patient-generated reviews be used to identify adverse 
event patterns, high-risk medications, and potential drug 
safety signals?

---

## Dataset
- Source: UCI Drug Review Dataset (Kaggle — Jessica Li)
- Size: 215,063 patient reviews
- Covers: 3,671 drugs across 917 conditions
- Period: 2008 — 2017

---

## Key Terms

**Adverse Event**
Any negative or unintended experience a patient reports 
while taking a medication. This includes side effects, 
allergic reactions, worsening symptoms, or any outcome 
the patient found harmful or unpleasant.

**Adverse Event Burden**
How heavily a drug or condition category is associated 
with negative patient experiences. A high adverse event 
burden means a large proportion of patients reported 
problems with that medication.

**Risk-Benefit Tension**
When a drug is highly effective at treating a condition 
but also causes significant adverse events. These drugs 
work well but patients suffer in the process — making 
them the most complex medications for doctors to prescribe.

**Pharmacovigilance**
The science of monitoring drug safety after medications 
reach the market. Pharmacovigilance teams at companies 
like Sanofi track patient reports to detect safety 
signals early and protect public health.

---

## Hypotheses
Before touching the data I wrote down 6 hypotheses 
and let the results decide.

H1: Reviews mentioning side effect keywords are 
    significantly associated with lower ratings

H2: Certain drug categories show disproportionately 
    high adverse event rates compared to others

H3: Mental health and pain management conditions 
    show higher adverse event burden than other 
    condition categories

H4: A measurable group of drugs shows high 
    effectiveness but also high side-effect burden 
    representing the highest risk-benefit tension

H5: NLP text features alone are sufficient to flag 
    reviews indicative of negative drug experiences 
    without relying on star ratings

H6: Drugs with higher effectiveness ratings do not 
    necessarily have lower adverse event burden

---

## What I Found

H1 — Confirmed
Adverse keywords negatively correlate with ratings
(r = -0.125, p < 0.0001). Interestingly the same 
words appear in both positive and negative reviews — 
context matters more than keyword presence alone. 
This is what motivated TF-IDF over simple matching.

H2 — Confirmed
Miconazole had a 73.2% adverse event rate while 
Campral had only 2.5% — a 70 point gap across drugs. 
Not all medications carry equal risk.

H3 — Partially Confirmed
Condition categories do vary significantly (18.5% 
to 40.1%) but Mental Health was not the highest. 
Infectious Disease (40.1%) and Contraception (34.6%) 
came out on top — the data surprised me here.

H4 — Confirmed
15 drugs showed high effectiveness (above 60%) AND 
high adverse event burden (above 30%) — Botox, 
Depakote, and Estradiol among them. These represent 
the most complex risk-benefit decisions for prescribers.

H5 — Confirmed
TF-IDF + Logistic Regression achieved AUC 0.911 using 
text alone. The strongest predictive terms were: worse, 
disappointed, stopped taking, wouldn't recommend, 
ineffective. Patient language carries real safety signal.

H6 — Confirmed (emerging finding)
High performing drugs can still carry significant 
adverse event burden. Effectiveness and tolerability 
are independent dimensions — something that gets 
lost when you only look at star ratings.

---

## Model Performance
Algorithm:   TF-IDF + Logistic Regression
             (class_weight = balanced)
AUC:         0.911
Recall:      84%
Accuracy:    83%
Features:    10,000 TF-IDF features (unigrams + bigrams)

Class balancing was applied because only 24.9% of 
reviews were adverse events. A naive model would 
just predict positive every time and look accurate 
without learning anything useful.

---

## SQL Analysis
7 business queries covering:
- Drug safety ranking by adverse event rate
- Condition level adverse event rates
- CTE drug safety scorecard (Critical/High/Medium/Low Risk)
- Window function — drug risk rank within condition category
- High volume + high adverse rate drug identification
- Year over year adverse event trend 2008 to 2017
- Risk-benefit drug scoring

Key finding: adverse event rates nearly doubled from 
18.6% in 2009 to 36.9% in 2017.

---

## Tools Used
- Python — Pandas, NLTK, Scikit-learn, Matplotlib
- NLP — TF-IDF, keyword extraction, text cleaning
- SQL — SQLite with CTEs and window functions
- Tableau Public — interactive safety dashboard

---

## Business Recommendations
1. The 23 Critical Risk drugs with 50%+ adverse rates 
   need immediate safety monitoring attention
2. Infectious Disease category has highest adverse 
   burden — antifungals and antibiotics driving it
3. Adverse event rates nearly doubled from 2009 to 
   2017 — this trend warrants investigation
4. Patient review language alone (AUC 0.911) can 
   support automated adverse event screening
5. Botox, Depakote and Estradiol present the highest 
   risk-benefit tension — high effectiveness but also 
   high adverse burden

---

## Dashboard
Interactive Tableau dashboard covering drug risk 
rankings, condition analysis, and safety trends:
[View Dashboard](https://public.tableau.com/views/DrugSafetyAdverseEventIntelligencePlatform/Dashboard1?:language=en-US&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

---

## Repository Structure
drug_safety_intelligence.ipynb — full analysis notebook
sql/drug_safety_queries.sql    — all 7 SQL queries
adverse_event_analysis.png     — H2/H4 risk-benefit charts
nlp_keyword_analysis.png       — H1 keyword frequency
tfidf_classification.png       — H5 model coefficients
dashboard_screenshot.png       — Tableau dashboard

---

## Project Status
✅ 215,063 reviews loaded and cleaned
✅ 6 features engineered
✅ 6 hypotheses tested
✅ 7 SQL queries with CTEs and window functions
✅ TF-IDF Logistic Regression AUC 0.911
✅ Tableau dashboard published
