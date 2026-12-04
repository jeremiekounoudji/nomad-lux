import { supabase } from './supabase';

/**
 * Client for the `gloswitch-payments` edge function.
 * All Gloswitch API calls (and the API key) live on the server. The browser only asks the
 * function to start/verify a payment for a booking it owns; it never decides a payment's status.
 */

export interface GloswitchMethod {
  code: string;
  label: string;
  country: string;
  country_name: string;
  logo: string;
  type: 'card' | 'momo';
}

export type PaymentOutcome = 'completed' | 'failed' | 'pending' | 'mismatch' | 'none';

export interface StartPaymentResult {
  status: 'pending' | 'completed';
  is_card?: boolean;
  payment_url?: string | null;
  reference?: string;
  already_paid?: boolean;
}

async function call<T>(action: string, body: Record<string, unknown> = {}): Promise<T> {
  const { data, error } = await supabase.functions.invoke('gloswitch-payments', {
    body: { action, ...body },
  });
  if (error) {
    // supabase-js hides the JSON error body of non-2xx responses in error.context
    let message = error.message;
    try {
      const ctx = (error as unknown as { context?: Response }).context;
      if (ctx && typeof ctx.json === 'function') {
        const payload = await ctx.json();
        if (payload?.error) message = String(payload.error);
      }
    } catch {
      /* keep the generic message */
    }
    throw new Error(message);
  }
  return data as T;
}

export const fetchPaymentMethods = async (): Promise<GloswitchMethod[]> =>
  (await call<{ methods: GloswitchMethod[] }>('methods')).methods ?? [];

export const startPayment = (params: {
  bookingId: string;
  method: string;
  phone?: string;
  phoneCountry?: string;
}): Promise<StartPaymentResult> =>
  call<StartPaymentResult>('initiate', {
    booking_id: params.bookingId,
    payment_method: params.method,
    phone: params.phone,
    phone_country: params.phoneCountry,
  });

export const checkPayment = async (bookingId: string): Promise<PaymentOutcome> =>
  (await call<{ status: PaymentOutcome }>('verify', { booking_id: bookingId })).status;

export interface PollOptions {
  intervalMs?: number;
  timeoutMs?: number;
  signal?: { cancelled: boolean };
}

/** Polls the server until the payment is settled (completed / failed / mismatch) or the timeout passes. */
export async function waitForPayment(
  bookingId: string,
  opts: PollOptions = {}
): Promise<PaymentOutcome> {
  const interval = opts.intervalMs ?? 4000;
  const deadline = Date.now() + (opts.timeoutMs ?? 120000);
  let last: PaymentOutcome = 'pending';
  while (Date.now() < deadline && !opts.signal?.cancelled) {
    try {
      last = await checkPayment(bookingId);
    } catch {
      last = 'pending'; // transient error: keep polling
    }
    if (last === 'completed' || last === 'failed' || last === 'mismatch') return last;
    await new Promise((r) => setTimeout(r, interval));
  }
  return last;
}

/** Admin: ask Gloswitch to refund (or reject) a refund request. Refunds settle asynchronously. */
export const processRefundRequest = (params: {
  refundRequestId: string;
  approvedAmount: number;
  adminNotes?: string;
  status: 'approved' | 'processed' | 'rejected';
}) =>
  call<{ success: boolean; status: string; refund_id?: string | null }>('refund', {
    refund_request_id: params.refundRequestId,
    approved_amount: params.approvedAmount,
    admin_notes: params.adminNotes,
    status: params.status,
  });
