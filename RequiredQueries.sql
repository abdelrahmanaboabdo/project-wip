USE ReliefLinkDB;
GO

SELECT
    D.donor_id,
    D.donor_name,
    SUM(P.pledged_amount) AS Total_Donations
FROM DONOR D
INNER JOIN PLEDGE P
    ON D.donor_id = P.donor_id
WHERE P.pledge_type = 'Money'
GROUP BY D.donor_id, D.donor_name
ORDER BY Total_Donations DESC;
GO

SELECT
    H.category,
    COUNT(DISTINCT H.family_id) AS Total_Families
FROM HANDOVER H
WHERE H.handover_date >=
      DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
  AND H.handover_date <
      DATEADD(MONTH, 1,
          DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1))
GROUP BY H.category
ORDER BY Total_Families DESC;
GO

SELECT
    RI.assessment_id,
    RI.item_no,
    RI.category,
    RI.quantity AS Requested_Quantity,
    ISNULL((
        SELECT SUM(C.quantity_covered)
        FROM COVERS C
        WHERE C.assessment_id = RI.assessment_id
          AND C.item_no = RI.item_no
    ), 0) AS Covered_Quantity,
    RI.quantity - ISNULL((
        SELECT SUM(C.quantity_covered)
        FROM COVERS C
        WHERE C.assessment_id = RI.assessment_id
          AND C.item_no = RI.item_no
    ), 0) AS Remaining_Quantity
FROM REQUEST_ITEM RI
WHERE RI.quantity > ISNULL((
    SELECT SUM(C.quantity_covered)
    FROM COVERS C
    WHERE C.assessment_id = RI.assessment_id
      AND C.item_no = RI.item_no
), 0);
GO

SELECT DISTINCT
    D.donor_id,
    D.donor_name,
    P.pledged_amount
FROM DONOR D
INNER JOIN PLEDGE P
    ON D.donor_id = P.donor_id
WHERE P.pledge_type = 'Money'
AND P.pledged_amount > (
    SELECT AVG(pledged_amount)
    FROM PLEDGE
    WHERE pledge_type = 'Money'
);
GO

SELECT DISTINCT
    D.donor_name,
    B.category,
    DP.point_name,
    L.location_name,
    DL.quantity_delivered
FROM DONOR D
INNER JOIN PLEDGE P
    ON D.donor_id = P.donor_id
INNER JOIN BATCH B
    ON P.pledge_id = B.pledge_id
INNER JOIN DELIVERS DL
    ON B.batch_id = DL.batch_id
INNER JOIN DISTRIBUTION_POINT DP
    ON DL.point_id = DP.point_id
INNER JOIN LOCATION L
    ON DP.location_id = L.location_id
WHERE P.pledge_type = 'Goods';
GO

SELECT
    D.donor_name,
    B.category,
    H.quantity,
    H.handover_date,
    F.family_id,
    DP.point_name,
    L.location_name,
    S.staff_name
FROM HANDOVER H
INNER JOIN FAMILY F
    ON H.family_id = F.family_id
INNER JOIN BATCH B
    ON H.batch_id = B.batch_id
INNER JOIN DISTRIBUTION_POINT DP
    ON H.point_id = DP.point_id
INNER JOIN LOCATION L
    ON DP.location_id = L.location_id
INNER JOIN STAFF S
    ON H.staff_id = S.staff_id
LEFT JOIN PLEDGE P
    ON B.pledge_id = P.pledge_id
LEFT JOIN DONOR D
    ON P.donor_id = D.donor_id
ORDER BY H.handover_date DESC;
GO

SELECT
    W.warehouse_name,
    B.batch_id,
    B.category,
    B.quantity_in_stock,
    B.expiry_date
FROM WAREHOUSE W
INNER JOIN BATCH B
    ON W.warehouse_id = B.warehouse_id
WHERE B.quantity_in_stock > 0
AND (
    B.expiry_date IS NULL
    OR B.expiry_date >= CAST(GETDATE() AS DATE)
)
ORDER BY
    CASE WHEN B.expiry_date IS NULL THEN 1 ELSE 0 END,
    B.expiry_date ASC;
GO

SELECT
    H1.family_id,
    H1.category,
    H1.handover_date AS First_Handover,
    H2.handover_date AS Second_Handover
FROM HANDOVER H1
INNER JOIN HANDOVER H2
    ON H1.family_id = H2.family_id
    AND H1.category = H2.category
    AND H1.handover_id < H2.handover_id
WHERE ABS(DATEDIFF(
    DAY,
    H1.handover_date,
    H2.handover_date
)) <= 14
ORDER BY H1.family_id, H1.category;
GO

SELECT
    PO.po_id,
    PO.supplier_name,
    PO.total_amount,
    PO.po_status,
    S.staff_name AS Approved_By,
    PO.approval_date
FROM PURCHASE_ORDER PO
LEFT JOIN STAFF S
    ON PO.approved_by = S.staff_id
WHERE PO.total_amount > 500000
ORDER BY PO.total_amount DESC;
GO

SELECT
    L.location_id,
    L.location_name,
    SUM(NA.families_count) AS Total_Families,
    SUM(NA.individuals_count) AS Total_Individuals,
    COUNT(NA.assessment_id) AS Total_Assessments
FROM LOCATION L
INNER JOIN NEEDS_ASSESSMENT NA
    ON L.location_id = NA.location_id
GROUP BY
    L.location_id,
    L.location_name
ORDER BY Total_Families DESC;
GO

SELECT W.warehouse_name, B.category, SUM(B.quantity_in_stock) AS total_stock
FROM WAREHOUSE W, BATCH B
WHERE W.warehouse_id = B.warehouse_id
  AND (B.expiry_date IS NULL OR B.expiry_date >= GETDATE())
GROUP BY W.warehouse_name, B.category
ORDER BY W.warehouse_name, B.category;
GO

SELECT YEAR(handover_date) AS aid_year, MONTH(handover_date) AS aid_month, category,
       COUNT(DISTINCT family_id) AS families_served,
       SUM(quantity) AS total_quantity
FROM HANDOVER
GROUP BY YEAR(handover_date), MONTH(handover_date), category
ORDER BY aid_year, aid_month, category;
GO

SELECT F.family_id, F.qr_card_no, F.family_size
FROM FAMILY F
WHERE NOT EXISTS (SELECT *
                  FROM HANDOVER H
                  WHERE H.family_id = F.family_id
                    AND H.category = 'Food'
                    AND H.handover_date >= DATEADD(DAY, -14, GETDATE()));
GO

SELECT D.donor_name, P.pledge_id, P.pledge_date, N.assessment_id,
       R.category, R.quantity AS requested, C.quantity_covered
FROM DONOR D, PLEDGE P, COVERS C, REQUEST_ITEM R, NEEDS_ASSESSMENT N
WHERE D.donor_id = P.donor_id
  AND P.pledge_id = C.pledge_id
  AND C.assessment_id = R.assessment_id AND C.item_no = R.item_no
  AND R.assessment_id = N.assessment_id
ORDER BY D.donor_name, P.pledge_date;
GO

SELECT F.qr_card_no, H.handover_date, H.category, H.quantity,
       S.staff_name, C.charity_name
FROM FAMILY F, HANDOVER H, STAFF S, CHARITY C
WHERE F.family_id = H.family_id
  AND H.staff_id = S.staff_id
  AND S.charity_id = C.charity_id
ORDER BY F.qr_card_no, H.handover_date;
GO

SELECT C.convoy_id, C.planned_date, C.convoy_status, W.warehouse_name,
       T.plate_number, CT.driver_name, CT.permit_no, CT.permit_status
FROM CONVOY C, WAREHOUSE W, CONVOY_TRUCK CT, TRUCK T
WHERE C.warehouse_id = W.warehouse_id
  AND C.convoy_id = CT.convoy_id
  AND CT.truck_id = T.truck_id
ORDER BY C.planned_date;
GO

SELECT W.warehouse_name, W.city, B.batch_id, B.category,
       B.quantity_in_stock, B.expiry_date
FROM WAREHOUSE W, BATCH B
WHERE W.warehouse_id = B.warehouse_id
  AND B.quantity_in_stock > 0
  AND B.expiry_date >= GETDATE()
  AND B.expiry_date <= DATEADD(DAY, 30, GETDATE())
ORDER BY B.expiry_date;
GO

