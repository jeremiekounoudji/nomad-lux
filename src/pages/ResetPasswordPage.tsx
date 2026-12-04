import React, { useEffect, useState } from 'react';
import { Card, CardBody, Input, Button, Link } from '@heroui/react';
import { Lock } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import toast from 'react-hot-toast';
import { supabase } from '../lib/supabase';
import { useTranslation } from '../lib/stores/translationStore';
import { ROUTES } from '../router/types';

const BRAND_INITIALS = 'NL';
const MIN_PASSWORD_LENGTH = 8;

const ResetPasswordPage: React.FC = () => {
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [hasRecoverySession, setHasRecoverySession] = useState<boolean | null>(null);
  const { t } = useTranslation(['auth', 'common']);
  const navigate = useNavigate();

  // The emailed link signs the user in with a short-lived recovery session
  // (detectSessionInUrl is enabled on the client).
  useEffect(() => {
    let cancelled = false;
    const { data: sub } = supabase.auth.onAuthStateChange((event, session) => {
      if (event === 'PASSWORD_RECOVERY' || session) setHasRecoverySession(true);
    });
    supabase.auth.getSession().then(({ data }) => {
      if (!cancelled && hasRecoverySession === null) setHasRecoverySession(!!data.session);
    });
    return () => {
      cancelled = true;
      sub.subscription.unsubscribe();
    };
  }, []);

  const handleSubmit = async () => {
    if (password.length < MIN_PASSWORD_LENGTH) {
      toast.error(t('auth.messages.passwordTooShort'));
      return;
    }
    if (password !== confirm) {
      toast.error(t('auth.messages.passwordsDontMatch'));
      return;
    }
    setIsLoading(true);
    try {
      const { error } = await supabase.auth.updateUser({ password });
      if (error) throw error;
      toast.success(t('auth.resetPassword.passwordReset'));
      await supabase.auth.signOut();
      navigate(ROUTES.LOGIN, { replace: true });
    } catch (err) {
      toast.error(err instanceof Error ? err.message : t('auth.messages.unexpectedError'));
    } finally {
      setIsLoading(false);
    }
  };

  const fieldClasses = {
    input: 'text-white placeholder:text-white/60',
    inputWrapper: 'h-12 bg-white/10 backdrop-blur-md border border-white/20',
    label: 'text-white/80',
  };

  return (
    <div
      className="relative flex min-h-screen items-center justify-center p-4"
      style={{
        backgroundImage:
          'url(https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1920&h=1080&fit=crop)',
        backgroundSize: 'cover',
        backgroundPosition: 'center',
      }}
    >
      <div className="absolute inset-0 bg-black/40 backdrop-blur-sm"></div>
      <Card className="z-10 w-full max-w-md border border-white/20 bg-white/10 shadow-2xl backdrop-blur-xl">
        <CardBody className="p-8">
          <div className="mb-8 text-center">
            <div className="mx-auto mb-4 flex size-16 items-center justify-center rounded-2xl bg-primary-500">
              <span className="text-xl font-bold text-white">{BRAND_INITIALS}</span>
            </div>
            <h1 className="mb-2 text-2xl font-bold text-white">{t('auth.resetPassword.title')}</h1>
            <p className="text-sm text-white/80">
              {hasRecoverySession === false
                ? t('auth.messages.resetLinkInvalid')
                : t('auth.resetPassword.subtitle')}
            </p>
          </div>

          {hasRecoverySession ? (
            <div className="space-y-6">
              <Input
                type="password"
                label={t('auth.resetPassword.newPassword')}
                value={password}
                onValueChange={setPassword}
                startContent={<Lock className="size-4 text-white/60" />}
                classNames={fieldClasses}
                isRequired
              />
              <Input
                type="password"
                label={t('auth.resetPassword.confirmPassword')}
                value={confirm}
                onValueChange={setConfirm}
                startContent={<Lock className="size-4 text-white/60" />}
                classNames={fieldClasses}
                isRequired
              />
              <Button
                color="primary"
                size="lg"
                className="w-full bg-primary-600 font-semibold text-white hover:bg-primary-700"
                onPress={handleSubmit}
                isLoading={isLoading}
                isDisabled={!password || !confirm}
              >
                {t('auth.resetPassword.resetPassword')}
              </Button>
            </div>
          ) : (
            <div className="text-center">
              <Link
                className="cursor-pointer text-sm text-white/80 hover:text-white"
                onPress={() => navigate(ROUTES.FORGOT_PASSWORD)}
              >
                {t('auth.forgotPassword.sendInstructions')}
              </Link>
            </div>
          )}
        </CardBody>
      </Card>
    </div>
  );
};

export default ResetPasswordPage;
