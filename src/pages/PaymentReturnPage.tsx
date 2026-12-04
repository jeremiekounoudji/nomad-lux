import React, { useEffect, useState } from 'react';
import { Button, Spinner } from '@heroui/react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import toast from 'react-hot-toast';
import { useTranslation } from '../lib/stores/translationStore';
import { waitForPayment, PaymentOutcome } from '../lib/gloswitch';
import { ROUTES } from '../router/types';

/** Where Gloswitch sends the buyer back after a card payment. The server decides the result. */
const PaymentReturnPage: React.FC = () => {
  const { t } = useTranslation(['booking', 'common']);
  const [params] = useSearchParams();
  const navigate = useNavigate();
  const bookingId = params.get('booking');
  const [outcome, setOutcome] = useState<PaymentOutcome | null>(null);

  useEffect(() => {
    if (!bookingId) {
      navigate(ROUTES.MY_BOOKINGS, { replace: true });
      return;
    }
    const signal = { cancelled: false };
    waitForPayment(bookingId, { signal, timeoutMs: 90000 }).then((result) => {
      if (signal.cancelled) return;
      setOutcome(result);
      if (result === 'completed') {
        toast.success(t('booking.messages.paymentSuccess'));
        navigate(ROUTES.MY_BOOKINGS, { replace: true });
      } else if (result === 'failed') {
        toast.error(t('booking.payment.notCompleted'));
        navigate(ROUTES.MY_BOOKINGS, { replace: true });
      }
    });
    return () => {
      signal.cancelled = true;
    };
  }, [bookingId, navigate, t]);

  return (
    <div className="mx-auto flex min-h-[60vh] max-w-md flex-col items-center justify-center gap-4 p-6 text-center">
      {outcome === null ? (
        <>
          <Spinner size="lg" />
          <p className="font-medium">{t('booking.payment.gloswitch.confirming')}</p>
        </>
      ) : (
        <>
          <p className="text-gray-700">
            {outcome === 'mismatch'
              ? t('booking.payment.gloswitch.mismatch')
              : t('booking.payment.gloswitch.timeout')}
          </p>
          <Button color="primary" onPress={() => navigate(ROUTES.MY_BOOKINGS)}>
            {t('booking.payment.gloswitch.backToBookings')}
          </Button>
        </>
      )}
    </div>
  );
};

export default PaymentReturnPage;
