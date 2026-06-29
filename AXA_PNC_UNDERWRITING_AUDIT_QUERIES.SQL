
### 📊 1. Demographic Risk & Portfolio Pricing Segmentation
-- Business Objective & Insight:
-- Segmented the customer base into age brackets to analyze financial reliability and credit health. 
-- By aggregating average credit scores and annual income across age groups, this insight helps the 
-- underwriting team spot which age brackets are low-risk premium drivers versus high-risk retail exposures.

SELECT
    CASE
        WHEN AGE < 30 THEN 'Under 30'
        WHEN AGE BETWEEN 30 AND 45 THEN '30-45' 
        WHEN AGE BETWEEN 46 AND 60 THEN '46-60'
        ELSE 'Above 60'
    END AS AGE_BRACKET,                                                            
    COUNT(*) AS TOTAL_CUSTOMERS,
    ROUND(AVG(CREDIT_SCORE), 2) AS AVG_CREDIT_SCORE,
    ROUND(AVG(ANNUAL_INCOME), 2) AS AVG_ANNUAL_INCOME
FROM AXA_CUSTOMERS
GROUP BY AGE_BRACKET;


### 💼 2. Top-Performing Distribution Channels & Premium Leaders
-- Business Objective & Insight:
-- Identified the Top 5 most valuable insurance agents based on cumulative premium collection. 
-- This ranking helps management isolate top sales drivers, assess if experience level directly 
-- correlates with high-value policy conversion, and structure performance-based corporate bonuses.

SELECT A.AGENT_NAME, A.REGION, A.EXPERIENCE_LEVEL,
       SUM(S.FINAL_PREMIUM) AS TOTAL_FINAL_PREMIUM
FROM AXA_AGENT_DETAILS A                                                           
JOIN AXA_POLICY_SALES S ON A.AGENT_ID = S.AGENT_ID
GROUP BY A.AGENT_NAME, A.REGION, A.EXPERIENCE_LEVEL
ORDER BY TOTAL_FINAL_PREMIUM DESC
LIMIT 5;


### 🎯 3. Multi-Policy Retention & Customer Loyalty Analysis
-- Business Objective & Insight:
-- Cross-referenced customers holding multiple concurrent active insurance contracts. 
-- High policy-to-customer concentration indexes strong brand loyalty and accounts for lower 
-- corporate acquisition costs. These specific profiles are premium targets for cross-selling.

SELECT CS.CUSTOMER_ID , CS.CUSTOMER_NAME  , COUNT(S.POLICY_STATUS) AS ACTIVE_POLICY_COUNT
FROM AXA_CUSTOMERS CS
JOIN AXA_POLICY_SALES S
ON CS.CUSTOMER_ID = S.CUSTOMER_ID
WHERE S.POLICY_STATUS = 'Active'
GROUP BY CS.CUSTOMER_ID , CS.CUSTOMER_NAME 
HAVING COUNT(S.POLICY_STATUS) > 1
ORDER BY ACTIVE_POLICY_COUNT DESC;


### 🌋 4. Catastrophic Exposure & Active Claim Tracking (Earthquake Zones)
-- Business Objective & Insight:
-- Flagged all properties in active seismic risk areas that have ongoing active exposure and have 
-- already hit the system with claims. This diagnostic ledger isolates high-vulnerability properties, 
-- giving the reinsurance team exact numbers on localized loss causes.

SELECT P.PROPERTY_ID, P.PROPERTY_TYPE,
       S.POLICY_ID, C.CLAIM_ID, C.LOSS_CAUSE
FROM AXA_PROPERTIES_DETAILS P
JOIN AXA_POLICY_SALES S ON P.PROPERTY_ID = S.PROPERTY_ID
JOIN AXA_CLAIM_TABLE C ON C.POLICY_ID = S.POLICY_ID
WHERE P.GEOGRAPHIC_RISK_ZONE = 'Earthquake Zone'
AND S.POLICY_STATUS = 'Active';


### 📈 5. Distribution Audit: High-Performing Agents Above Corporate Average
-- Business Objective & Insight:
-- Built a dynamic CTE layer to isolate elite insurance agents whose total sales exceed the national 
-- operational baseline average. This enables leadership to isolate baseline-beating sales strategies 
-- and benchmark standard performance metrics.

WITH PERAGNETFPRE AS (SELECT AGENT_ID , SUM(FINAL_PREMIUM) AS TOTAL_FINAL_PREMIUM
					  FROM AXA_POLICY_SALES
					  GROUP BY AGENT_ID )
SELECT A.AGENT_NAME, A.REGION, A.EXPERIENCE_LEVEL ,E.TOTAL_FINAL_PREMIUM
FROM AXA_AGENT_DETAILS A
JOIN  PERAGNETFPRE E
ON A.AGENT_ID = E.AGENT_ID
WHERE E.TOTAL_FINAL_PREMIUM > (SELECT AVG(TOTAL_FINAL_PREMIUM) FROM PERAGNETFPRE );


### ⚖️ 6. Agency Underwriting Margin Analysis (Sales vs. Claims Variance)
-- Business Objective & Insight:
-- Leveraged multi-CTE processing to evaluate individual agency profit margins by mapping sales against 
-- absolute claim hit volumes. Isolating agents with a total claim ratio under 100% flags profitable 
-- books of business that minimize financial leakage.

WITH AGENTSALES AS (SELECT AGENT_ID, SUM(FINAL_PREMIUM) AS TOTAL_PREMIUM FROM AXA_POLICY_SALES
					GROUP BY  AGENT_ID),
	AGENTCLAIMS AS (SELECT S.AGENT_ID, SUM(C.CLAIMED_AMOUNT) AS TOTAL_CLAIMED FROM AXA_CLAIM_TABLE C
					JOIN AXA_POLICY_SALES S ON C.POLICY_ID = S.POLICY_ID
					GROUP BY S.AGENT_ID)
SELECT A.AGENT_NAME, S.TOTAL_PREMIUM, C.TOTAL_CLAIMED, ROUND((C.TOTAL_CLAIMED * 100.0 / S.TOTAL_PREMIUM), 2) AS CLAIM_RATIO_PERCENT
FROM AGENTSALES S
JOIN AGENTCLAIMS C ON S.AGENT_ID = C.AGENT_ID
JOIN AXA_AGENT_DETAILS A ON S.AGENT_ID = A.AGENT_ID
WHERE ROUND((C.TOTAL_CLAIMED * 100.0 / S.TOTAL_PREMIUM), 2)  < 100;


### 🏠 7. Real-Estate Portfolio Pricing Deviation Audit
-- Business Objective & Insight:
-- Calculated real-time historical premium averages grouped by specific building structures, filtering 
-- policies priced significantly above their asset-class average baseline. This allows pricing auditors 
-- to evaluate if premium spikes match actual underlying risks.

WITH FINAL_PRE_PER_PTYPE AS (SELECT P.PROPERTY_TYPE , ROUND(AVG(S.FINAL_PREMIUM),2) AS AVG_PREMIUM
							 FROM AXA_POLICY_SALES S
							 JOIN AXA_PROPERTIES_DETAILS P
							 ON S.PROPERTY_ID = P.PROPERTY_ID
							 GROUP BY P.PROPERTY_TYPE)
SELECT S.POLICY_ID, P.PROPERTY_TYPE, S.FINAL_PREMIUM, F.AVG_PREMIUM
FROM AXA_POLICY_SALES S
JOIN AXA_PROPERTIES_DETAILS P 
ON S.PROPERTY_ID = P.PROPERTY_ID
JOIN FINAL_PRE_PER_PTYPE F 
ON P.PROPERTY_TYPE = F.PROPERTY_TYPE
WHERE S.FINAL_PREMIUM > F.AVG_PREMIUM
ORDER BY F.AVG_PREMIUM DESC;


### 🛡️ 8. Credit Risk Exposure Metric Matrix on Active Books
-- Business Objective & Insight:
-- Mapped credit-driven macroeconomic profiles against active corporate policies to determine active portfolio 
-- concentration percentages. This insight quantifies exposure to subprime borrowers (High Risk), safeguarding 
-- premium collection metrics.

WITH CustomerRisk AS (SELECT
						CREDIT_SCORE,
	  				CASE 
	      				WHEN CREDIT_SCORE < 650 THEN 'HIGH RISK'                                             
		  				WHEN CREDIT_SCORE BETWEEN 650 AND 750 THEN 'MEDIUM RISK'
		  				ELSE 'LOW RISK'
		 				END AS RISK_CATEGORY
				FROM AXA_CUSTOMERS)
SELECT K.RISK_CATEGORY, COUNT(S.POLICY_ID) TOTAL_ACTIVE_POLICIES,
 						ROUND(100.0 * COUNT(S.POLICY_ID) / (SELECT COUNT(*) FROM AXA_POLICY_SALES WHERE Policy_Status = 'Active'),2) AS TOTAL_PERCENTAGE_ACTIVE_POLICIES
FROM AXA_POLICY_SALES S
JOIN AXA_CUSTOMERS C
ON S.CUSTOMER_ID = C.CUSTOMER_ID
JOIN CustomerRisk K
ON C.CREDIT_SCORE = K.CREDIT_SCORE
WHERE S.POLICY_STATUS = 'Active'
GROUP BY K.RISK_CATEGORY


### 🔍 9. Unprofitable Distribution Identification (Loss Ratio > 70%)
-- Business Objective & Insight:
-- Flagged financial leakages by isolating brokers/agents bringing in claim ratios above the 70% threshold. 
-- This insight directly enables underwriting executives to take strict corrective actions, such as 
-- audit interventions or modifying agency contracts.

WITH AGENT_LOSS AS (SELECT S.AGENT_ID , ROUND((SUM(C.CLAIMED_AMOUNT)*100/SUM(S.FINAL_PREMIUM)),2) AS LOSS_RATIO
					FROM AXA_CLAIM_TABLE C
					JOIN AXA_POLICY_SALES S                                                   
					ON C.POLICY_ID = S.POLICY_ID
					WHERE C.CLAIM_STATUS = 'Approved'
					GROUP BY S.AGENT_ID)
SELECT A.AGENT_ID, A.AGENT_NAME , L.LOSS_RATIO
FROM AXA_AGENT_DETAILS A
JOIN AGENT_LOSS L
ON A.AGENT_ID =  L.AGENT_ID
WHERE L.LOSS_RATIO > 70;


### 🧬 10. Demographic Wealth Segmentation (Top Earners by Gender Bracket)
-- Business Objective & Insight:
-- Executed localized partitioning using advanced SQL window indexing to extract the Top 3 highest earning 
-- clients across genders. This demographic classification feeds the high-net-worth (HNW) target marketing engine.

WITH CUSTOMER_RANK AS (SELECT  CUSTOMER_ID, CUSTOMER_NAME, GENDER, ANNUAL_INCOME,
        ROW_NUMBER() OVER (PARTITION BY GENDER ORDER BY ANNUAL_INCOME DESC) AS RANK_INCOME                   
    						FROM AXA_CUSTOMERS)
SELECT CUSTOMER_ID, CUSTOMER_NAME, GENDER, ANNUAL_INCOME, RANK_INCOME
FROM CUSTOMER_RANK
WHERE RANK_INCOME <= 3;


### 🚨 11. High-Frequency Suspicious Claimants Ledger
-- Business Objective & Insight:
-- Isolated policyholders tracking multi-strike claim submission structures. Customers processing more than 
-- a single claim hits are flagged for internal fraud mitigation sweeps, saving corporate payouts.

WITH REPEAT_CLAIMANTS AS (SELECT S.CUSTOMER_ID,CU.CUSTOMER_NAME,COUNT(C.CLAIM_ID) AS CLAIM_COUNT
    						FROM AXA_CUSTOMERS CU
    						JOIN AXA_POLICY_SALES S
      						ON CU.CUSTOMER_ID = S.CUSTOMER_ID
    						JOIN AXA_CLAIM_TABLE C                                                    
      						ON S.POLICY_ID = C.POLICY_ID
    						GROUP BY S.CUSTOMER_ID, CU.CUSTOMER_NAME
    						HAVING COUNT(C.CLAIM_ID) > 1)
SELECT CUSTOMER_ID, CUSTOMER_NAME, CLAIM_COUNT
FROM REPEAT_CLAIMANTS;


### 🗺️ 12. Regional Portfolio Performance & Underwriting Net Margin Analysis
-- Business Objective & Insight:
-- Formulated a comprehensive regional P&L matrix tracking gross volumes, absolute premiums collected, 
-- claims outgo, and final net margins. This gives c-suite leaders a direct dashboard to adjust geographic risk 
-- limits or pull back operations from loss-making states.

WITH RegionPerformance AS (SELECT A.REGION ,COUNT(S.POLICY_ID) AS TOTAL_POLICIES_SOLD,
											SUM(S.FINAL_PREMIUM) AS TOATL_PRE_COLLECTED,
											SUM(C.CLAIMED_AMOUNT) AS TOTAL_APPROVED_CLAIM,
											(SUM(S.FINAL_PREMIUM) - SUM(C.CLAIMED_AMOUNT)) AS PROFIT_                      
											FROM AXA_POLICY_SALES S
											JOIN AXA_CLAIM_TABLE C
											ON S.POLICY_ID = C.POLICY_ID
											JOIN AXA_AGENT_DETAILS A
											ON A.AGENT_ID = S.AGENT_ID
											WHERE C.CLAIM_STATUS = 'Approved'
											GROUP BY A.REGION)
SELECT REGION , TOTAL_POLICIES_SOLD , TOATL_PRE_COLLECTED , TOTAL_APPROVED_CLAIM , PROFIT_
FROM RegionPerformance;


### 💍 13. Marital Status Income Rank Profiling
-- Business Objective & Insight:
-- Extracted the single highest income earner partitioned within individual marital status cohorts. This specialized 
-- demographic filter supports multi-line product grouping configurations and family risk package design.

SELECT CUSTOMER_ID,CUSTOMER_NAME,MARITAL_STATUS,ANNUAL_INCOME
FROM (SELECT CUSTOMER_ID,CUSTOMER_NAME,MARITAL_STATUS,ANNUAL_INCOME,                                       
DENSE_RANK() OVER (PARTITION BY MARITAL_STATUS ORDER BY ANNUAL_INCOME DESC) AS INCOME_RANK
FROM AXA_CUSTOMERS) AS T
WHERE INCOME_RANK = 1;


### 📈 14. Month-Over-Month Premium Revenue Delta Tracking
-- Business Objective & Insight:
-- Applied SQL LAG window structures to extract chronological month-over-month sales trends and premium delta rates. 
-- Tracking continuous income swings helps financial risk models anticipate cyclical cash flows.

SELECT 
    EXTRACT(MONTH FROM  POLICY_BIND_DATE) AS Month,
    SUM(FINAL_PREMIUM) AS Total_Premium,
    LAG(SUM(FINAL_PREMIUM)) OVER (ORDER BY  EXTRACT(MONTH FROM  POLICY_BIND_DATE)) AS Previous_Month_Premium,
    SUM(FINAL_PREMIUM) - LAG(SUM(FINAL_PREMIUM)) OVER (ORDER BY  EXTRACT(MONTH FROM  POLICY_BIND_DATE)) AS Change_From_Previous    
FROM AXA_POLICY_SALES
GROUP BY  EXTRACT(MONTH FROM  POLICY_BIND_DATE)
ORDER BY Month;


### 🎖️ 15. Regional Agency Leaders and Volume Rank Analysis
-- Business Objective & Insight:
-- Partitioned agents within individual regions to rank them based on transaction volume counts. Showcasing 
-- only the Top 2 agents highlights regional sales champions and streamlines market-share growth insights.

WITH TOP_AGENT AS (SELECT  A.REGION, S.AGENT_ID, COUNT(S.POLICY_ID) AS TOTAL_POLICIES, DENSE_RANK() OVER (PARTITION BY A.REGION ORDER BY COUNT(S.POLICY_ID) DESC) AS AGENT_RANK
				FROM AXA_POLICY_SALES S
				JOIN AXA_AGENT_DETAILS A                                      
				ON S.AGENT_ID = A.AGENT_ID
				GROUP BY A.REGION, S.AGENT_ID)
SELECT REGION , AGENT_ID , AGENT_RANK
FROM TOP_AGENT
WHERE AGENT_RANK IN (1,2);


### 🚩 16. Portfolio Underwriting Audit: High-Risk Critical Broker Leakage
-- Business Objective & Insight:
-- Pinpointed distribution streams driving severe operational losses by filtering agents tracking 
-- an approved loss ratio exceeding the 80% boundary. This insight serves as a primary control list 
-- for re-evaluating external agency business and preventing severe loss payouts.

SELECT  A.AGENT_ID, A.AGENT_NAME,  A.REGION,  
		ROUND((SUM(CASE WHEN C.CLAIM_STATUS = 'Approved' THEN C.APPROVED_AMOUNT ELSE 0 END) * 100.0) / NULLIF(SUM(S.FINAL_PREMIUM), 0), 2) AS LOSS_RATIO
FROM AXA_AGENT_DETAILS A
JOIN AXA_POLICY_SALES S 
ON A.AGENT_ID = S.AGENT_ID                                                        
LEFT JOIN AXA_CLAIM_TABLE C 
ON S.POLICY_ID = C.POLICY_ID 
GROUP BY A.AGENT_ID, A.AGENT_NAME, A.REGION
HAVING  (SUM(CASE WHEN C.CLAIM_STATUS = 'Approved' THEN C.APPROVED_AMOUNT ELSE 0 END) * 100.0)  / NULLIF(SUM(S.FINAL_PREMIUM), 0) > 80;


### 💎 17. Multi-Dimensional Portfolio Financial Health Matrices
-- Business Objective & Insight:
-- Created a professional matrix dividing policy volumes by customer income versus credit standing tiers. 
-- This distribution matrix exposes if company policies are concentrated in high-value stable sectors or 
-- volatile low-scoring brackets.

SELECT 
		CASE 
			WHEN A.ANNUAL_INCOME >= 500000 AND A.CREDIT_SCORE >= 800 THEN '(1)'
			WHEN A.ANNUAL_INCOME >= 500000 AND A.CREDIT_SCORE < 800 THEN '(2)'
			WHEN A.ANNUAL_INCOME < 500000 AND A.CREDIT_SCORE >= 800 THEN '(3)'
			WHEN A.ANNUAL_INCOME < 500000 AND A.CREDIT_SCORE < 800 THEN '(4)'                        
			ELSE '0'
		END AS CUSTOMER_SIGMENTATION,
		COUNT (S.POLICY_ID)
FROM AXA_CUSTOMERS A
JOIN AXA_POLICY_SALES S
ON A.CUSTOMER_ID = S.CUSTOMER_ID
GROUP BY CUSTOMER_SIGMENTATION 
ORDER BY CUSTOMER_SIGMENTATION
