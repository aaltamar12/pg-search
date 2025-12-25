-- Sample documents for full-text search testing
INSERT INTO documents (title, body, created_at) VALUES
  ('Invoice Processing Guide',
   'Learn how to process invoices efficiently. Payment terms, approval workflows, and bank transfer instructions.',
   '2025-10-01'),
  ('Bank Transfer FAQ',
   'Frequently asked questions about bank transfers, wire payments, SWIFT codes, and international transactions.',
   '2025-10-05'),
  ('Payment Reconciliation',
   'How to reconcile payments against invoices. Matching strategies, partial payments, and currency conversion.',
   '2025-10-10'),
  ('Expense Report Policy',
   'Company policy for submitting expense reports. Reimbursement process, receipts, and approval chain.',
   '2025-10-15'),
  ('Accounts Payable Workflow',
   'End-to-end accounts payable process from purchase order to invoice to payment disbursement.',
   '2025-10-20'),
  ('Treasury Cash Management',
   'Daily cash positioning, liquidity forecasting, and short-term investment of idle funds.',
   '2025-10-25'),
  ('FX Hedging Strategy',
   'Managing foreign exchange risk through forward contracts, options, and natural hedging techniques.',
   '2025-11-01')
ON CONFLICT DO NOTHING;

-- Rebuild tsvector if using generated column
-- UPDATE documents SET search_vector = to_tsvector('english', title || ' ' || body);
