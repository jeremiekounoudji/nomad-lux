// Payment Record interfaces for the booking system

export type PaymentMethod =
  | 'stripe'
  | 'paypal'
  | 'bank_transfer'
  | 'fedapay_card'
  | 'fedapay_mobile_money'
  | 'fedapay_bank_transfer'
  | 'gloswitch_card'
  | 'gloswitch_mobile_money';
export type PaymentRecordStatus =
  | 'pending'
  | 'processing'
  | 'completed'
  | 'failed'
  | 'refunded'
  | 'partial_refund';
export type PayoutStatus =
  | 'pending'
  | 'approved'
  | 'available'
  | 'processing'
  | 'completed'
  | 'failed';

export interface PaymentRecord {
  id: string;
  booking_id: string;

  // Payment Details
  payment_method: PaymentMethod;
  payment_provider: string; // 'gloswitch' (current), 'fedapay' (legacy records)
  payment_intent_id?: string; // Merchant order id sent to the provider
  amount: number;
  currency: string;

  // Status & Fees
  payment_status: PaymentRecordStatus;
  processing_fee: number;
  platform_fee: number; // FedaPay or other platform fees
  net_amount: number;

  // Host Payout Management
  free_at_date?: string; // When payment can be cashed out by host
  payout_status: PayoutStatus;
  payout_date?: string;
  payout_reference?: string;

  // Metadata
  payment_metadata: Record<string, unknown>;
  failure_reason?: string;
  refund_amount: number;
  refund_reason?: string;

  // Timestamps
  initiated_at: string;
  completed_at?: string;
  refunded_at?: string;
  created_at: string;
  updated_at: string;
}

// For creating payment records
export interface PaymentRecordCreateData {
  booking_id: string;
  payment_method: PaymentMethod;
  payment_provider: string;
  payment_intent_id?: string;
  amount: number;
  currency: string;
  processing_fee: number;
  platform_fee: number;
  net_amount: number;
  payment_metadata?: Record<string, unknown>;
}

// For payment processing
export interface PaymentProcessingData {
  payment_method: PaymentMethod;
  payment_provider: string;
  amount: number;
  currency: string;
  booking_id: string;
  guest_id: string;
  host_id: string;
  property_id: string;
}

// Payment result from processing
export interface PaymentResult {
  success: boolean;
  payment_record_id?: string;
  payment_intent_id?: string;
  error_message?: string;
  payment_status: PaymentRecordStatus;
}

// Refund calculation result (from RPC function)
export interface RefundCalculation {
  refund_amount: number;
  refund_percentage: number;
  policy_applied: string;
  hours_before_checkin: number;
  total_paid: number;
  processing_fee: number;
  net_refund: number;
  refund_breakdown: Record<string, unknown>;
}

// FedaPay specific interfaces
export interface FedaPayPaymentIntent {
  id: string;
  amount: number;
  currency: string;
  status: 'pending' | 'processing' | 'succeeded' | 'failed';
  payment_method_types: string[];
  metadata: Record<string, unknown>;
}

export interface FedaPayWebhookEvent {
  id: string;
  type: 'payment.succeeded' | 'payment.failed' | 'payout.paid' | 'refund.processed';
  data: {
    object: unknown;
  };
  created: number;
}

export interface RefundStatus {
  refund_request_id: string;
  requested_amount: number;
  approved_amount: number | null;
  refund_reason: string;
  status: 'pending' | 'approved' | 'processed' | 'failed' | 'rejected';
  admin_notes: string | null;
  processed_at: string | null;
  created_at: string;
}

export interface AdminRefundRequest {
  id: string;
  booking_id: string;
  payment_record_id: string;
  requested_amount: number;
  approved_amount: number | null;
  refund_reason: string;
  status: 'pending' | 'approved' | 'processed' | 'failed' | 'rejected';
  admin_notes: string | null;
  processed_at: string | null;
  created_at: string;
  updated_at: string;
  booking: {
    id: string;
    guest_id: string;
    total_amount: number;
    status: string;
    cancellation_reason: string;
    cancelled_at: string;
    properties: {
      title: string;
      images: string[];
    };
    guest_user: {
      display_name: string;
      email: string;
      phone: string;
    };
  };
}
