# E-Commerce Funnel Analysis using PostgreSQL

## Overview

This project analyzes user behavior across an e-commerce conversion funnel using PostgreSQL. The objective was to identify where users drop off, evaluate marketing channel performance, measure conversion efficiency, and understand revenue generation.

## Dataset

The dataset contains user interaction events with the following information:

* Event ID
* User ID
* Event Type
* Event Timestamp
* Product ID
* Traffic Source
* Purchase Amount

Funnel stages analyzed:

```text
Page View → Add to Cart → Checkout → Payment → Purchase
```

## Analysis Performed

### Data Quality Checks

* Missing value analysis
* Duplicate event detection
* Distinct user analysis

### Funnel Analysis

* Users at each funnel stage
* Stage-wise conversion rates
* Funnel drop-off identification

### Channel Performance

* Funnel performance by traffic source
* Conversion comparison across channels

### Time-to-Conversion

* Average View → Cart time
* Average Cart → Purchase time
* Average end-to-end conversion time

### Revenue Analysis

* Total revenue
* Average order value
* Revenue per buyer
* Revenue per visitor

## Key Findings

* Only 31.21% of visitors added products to their cart.
* The largest drop-off occurred between Page View and Add to Cart.
* Email traffic delivered the strongest conversion performance.
* Social traffic generated engagement but showed weak conversion rates.
* Users completed purchases in an average of 24 minutes, indicating that most conversions occurred within a single session.
* Total revenue generated during the analysis period was ₹76,037.93.

## Recommendations

1. Improve product pages to increase Add-to-Cart conversions.
2. Increase investment in email marketing campaigns.
3. Optimize social traffic acquisition and landing pages.
4. Continue scaling high-performing paid campaigns.


