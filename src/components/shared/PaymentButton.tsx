import React, { useCallback, useEffect, useRef, useState } from 'react';
import {
  Button,
  Input,
  Modal,
  ModalBody,
  ModalContent,
  ModalFooter,
  ModalHeader,
  Radio,
  RadioGroup,
  Select,
  SelectItem,
  Spinner,
  useDisclosure,
} from '@heroui/react';
import toast from 'react-hot-toast';
import { useBookingManagement } from '../../hooks/useBookingManagement';
import { useTranslation } from '../../lib/stores/translationStore';
import {
  fetchPaymentMethods,
  startPayment,
  waitForPayment,
  GloswitchMethod,
  PaymentOutcome,
} from '../../lib/gloswitch';

interface PaymentBooking {
  id: string;
  total_amount: number;
  properties?: { title?: string };
}

interface PaymentButtonProps {
  booking: PaymentBooking;
  onPaymentSuccess?: (booking: PaymentBooking) => void;
  onPaymentError?: (error: string) => void;
  className?: string;
  children?: React.ReactNode;
  size?: 'sm' | 'md' | 'lg';
  disabled?: boolean;
  variant?: 'solid' | 'flat' | 'bordered' | 'light' | 'faded' | 'shadow' | 'ghost';
  color?: 'default' | 'primary' | 'secondary' | 'success' | 'warning' | 'danger';
}

type Step = 'form' | 'waiting' | 'done';

export const PaymentButton: React.FC<PaymentButtonProps> = ({
  booking,
  onPaymentSuccess,
  onPaymentError,
  className = '',
  children,
  size = 'lg',
  disabled = false,
  variant = 'solid',
  color = 'primary',
}) => {
  const { t } = useTranslation(['booking', 'common']);
  const { isOpen, onOpen, onClose } = useDisclosure();
  const { loadGuestBookings } = useBookingManagement();

  const [methods, setMethods] = useState<GloswitchMethod[]>([]);
  const [loadingMethods, setLoadingMethods] = useState(false);
  const [methodCode, setMethodCode] = useState('');
  const [phoneCountry, setPhoneCountry] = useState('');
  const [phone, setPhone] = useState('');
  const [step, setStep] = useState<Step>('form');
  const [submitting, setSubmitting] = useState(false);
  const [message, setMessage] = useState('');
  const [outcome, setOutcome] = useState<PaymentOutcome | null>(null);
  const poll = useRef({ cancelled: false });

  const selected = methods.find((m) => m.code === methodCode);
  const isCard = selected?.type === 'card';

  // Countries that have at least one mobile money method, for the phone number prefix
  const phoneCountries = Array.from(
    new Map(
      methods
        .filter((m) => m.type === 'momo' && m.country)
        .map((m) => [m.country, m.country_name || m.country.toUpperCase()])
    )
  );

  const reset = useCallback(() => {
    poll.current = { cancelled: false };
    setStep('form');
    setMessage('');
    setOutcome(null);
    setSubmitting(false);
  }, []);

  const handleOpen = async () => {
    if (disabled) return;
    reset();
    onOpen();
    setLoadingMethods(true);
    try {
      const list = await fetchPaymentMethods();
      setMethods(list);
      if (list.length) {
        setMethodCode(list[0].code);
        setPhoneCountry(list.find((m) => m.type === 'momo')?.country ?? '');
      }
    } catch (err) {
      const msg = err instanceof Error ? err.message : t('booking.payment.gloswitch.loadFailed');
      setMessage(msg);
    } finally {
      setLoadingMethods(false);
    }
  };

  const handleClose = () => {
    poll.current.cancelled = true;
    onClose();
  };

  useEffect(
    () => () => {
      poll.current.cancelled = true;
    },
    []
  );

  const finish = async (result: PaymentOutcome) => {
    setOutcome(result);
    setStep('done');
    if (result === 'completed') {
      toast.success(t('booking.messages.paymentSuccess'));
      try {
        await loadGuestBookings();
      } catch (e) {
        console.error('Failed to refresh bookings', e);
      }
      onPaymentSuccess?.(booking);
    } else if (result === 'failed') {
      onPaymentError?.(t('booking.payment.notCompleted'));
    }
  };

  const handlePay = async () => {
    if (!selected) return;
    setSubmitting(true);
    setMessage('');
    try {
      const started = await startPayment({
        bookingId: booking.id,
        method: selected.code,
        phone: isCard ? undefined : phone,
        phoneCountry: isCard ? undefined : phoneCountry || selected.country,
      });
      if (started.already_paid || started.status === 'completed') {
        await finish('completed');
        return;
      }
      if (started.is_card && started.payment_url) {
        // Card payments happen on the Gloswitch page, which sends the buyer back to /payment/return
        window.location.assign(started.payment_url);
        return;
      }
      setStep('waiting');
      poll.current = { cancelled: false };
      const result = await waitForPayment(booking.id, { signal: poll.current });
      if (poll.current.cancelled) return;
      await finish(result);
    } catch (err) {
      const msg = err instanceof Error ? err.message : t('booking.payment.initFailed');
      setMessage(msg);
      setStep('form');
      onPaymentError?.(msg);
    } finally {
      setSubmitting(false);
    }
  };

  const canPay = !!selected && (isCard || phone.replace(/\D/g, '').length >= 6) && !submitting;

  return (
    <div className="relative">
      <Button
        color={color}
        variant={variant}
        size={size}
        fullWidth
        className={`bg-primary-600 font-medium text-white shadow-sm hover:bg-primary-700 ${className}`}
        onPress={handleOpen}
        isDisabled={disabled}
      >
        {children ?? t('booking.actions.payNow')}
      </Button>

      <Modal
        isOpen={isOpen}
        onClose={handleClose}
        isDismissable={step !== 'waiting'}
        placement="center"
        scrollBehavior="inside"
      >
        <ModalContent>
          <ModalHeader>{t('booking.payment.gloswitch.title')}</ModalHeader>
          <ModalBody>
            {step === 'form' && (
              <div className="space-y-4">
                {loadingMethods && (
                  <div className="flex justify-center py-6">
                    <Spinner />
                  </div>
                )}
                {!loadingMethods && methods.length === 0 && (
                  <p className="text-sm text-danger">
                    {message || t('booking.payment.gloswitch.noMethods')}
                  </p>
                )}
                {methods.length > 0 && (
                  <>
                    <RadioGroup
                      label={t('booking.payment.gloswitch.chooseMethod')}
                      value={methodCode}
                      onValueChange={setMethodCode}
                    >
                      {methods.map((m) => (
                        <Radio
                          key={m.code}
                          value={m.code}
                          description={m.country_name || undefined}
                        >
                          {m.label}
                        </Radio>
                      ))}
                    </RadioGroup>
                    {!isCard && (
                      <div className="space-y-2">
                        {phoneCountries.length > 1 && (
                          <Select
                            label={t('booking.payment.gloswitch.country')}
                            selectedKeys={phoneCountry ? [phoneCountry] : []}
                            onChange={(e) => setPhoneCountry(e.target.value)}
                          >
                            {phoneCountries.map(([code, name]) => (
                              <SelectItem key={code}>{name}</SelectItem>
                            ))}
                          </Select>
                        )}
                        <Input
                          type="tel"
                          label={t('booking.payment.gloswitch.phone')}
                          description={t('booking.payment.gloswitch.phoneHint')}
                          value={phone}
                          onValueChange={setPhone}
                          inputMode="tel"
                        />
                      </div>
                    )}
                    {isCard && (
                      <p className="text-sm text-gray-600">
                        {t('booking.payment.gloswitch.cardRedirect')}
                      </p>
                    )}
                    {message && <p className="text-sm text-danger">{message}</p>}
                  </>
                )}
              </div>
            )}

            {step === 'waiting' && (
              <div className="flex flex-col items-center gap-4 py-6 text-center">
                <Spinner size="lg" />
                <p className="font-medium">{t('booking.payment.gloswitch.waitingTitle')}</p>
                <p className="text-sm text-gray-600">
                  {t('booking.payment.gloswitch.waitingMobile')}
                </p>
              </div>
            )}

            {step === 'done' && (
              <div className="py-6 text-center">
                {outcome === 'completed' && (
                  <p className="font-medium text-success">{t('booking.payment.success')}</p>
                )}
                {outcome === 'failed' && (
                  <p className="font-medium text-danger">{t('booking.payment.notCompleted')}</p>
                )}
                {outcome === 'mismatch' && (
                  <p className="text-sm text-warning">{t('booking.payment.gloswitch.mismatch')}</p>
                )}
                {(outcome === 'pending' || outcome === 'none') && (
                  <p className="text-sm text-gray-600">{t('booking.payment.gloswitch.timeout')}</p>
                )}
              </div>
            )}
          </ModalBody>
          <ModalFooter>
            {step === 'form' && (
              <>
                <Button variant="light" onPress={handleClose}>
                  {t('common.buttons.cancel', { defaultValue: 'Cancel' })}
                </Button>
                <Button
                  color="primary"
                  onPress={handlePay}
                  isLoading={submitting}
                  isDisabled={!canPay}
                >
                  {t('booking.payment.gloswitch.pay')}
                </Button>
              </>
            )}
            {step === 'done' && (
              <>
                {outcome === 'failed' && (
                  <Button variant="flat" onPress={reset}>
                    {t('booking.payment.tryAgain')}
                  </Button>
                )}
                <Button color="primary" onPress={handleClose}>
                  {t('common.buttons.close', { defaultValue: 'Close' })}
                </Button>
              </>
            )}
          </ModalFooter>
        </ModalContent>
      </Modal>
    </div>
  );
};

export default PaymentButton;
