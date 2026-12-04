import React, { useState } from 'react';
import { Card, CardBody, Input, Button, Link } from '@heroui/react';
import { Mail, ArrowLeft } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import toast from 'react-hot-toast';
import { supabase } from '../lib/supabase';
import { useTranslation } from '../lib/stores/translationStore';
import { ROUTES } from '../router/types';

const BRAND_INITIALS = 'NL';

const ForgotPasswordPage: React.FC = () => {
  const [email, setEmail] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [sent, setSent] = useState(false);
  const { t } = useTranslation(['auth', 'common']);
  const navigate = useNavigate();

  const handleSubmit = async () => {
    if (!email) {
      toast.error(t('auth.messages.fillAllFields'));
      return;
    }
    setIsLoading(true);
    try {
      const { error } = await supabase.auth.resetPasswordForEmail(email, {
        redirectTo: `${window.location.origin}${ROUTES.RESET_PASSWORD}`,
      });
      // Do not reveal whether the email exists: always show the same confirmation,
      // except for rate-limit style errors the user can act on.
      if (error && error.status === 429) {
        toast.error(error.message);
        return;
      }
      setSent(true);
    } catch (err) {
      toast.error(err instanceof Error ? err.message : t('auth.messages.unexpectedError'));
    } finally {
      setIsLoading(false);
    }
  };

  const goToLogin = () => navigate(ROUTES.LOGIN);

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
      <Button
        isIconOnly
        variant="flat"
        className="absolute left-6 top-6 z-20 border border-white/30 bg-white/20 text-white backdrop-blur-md hover:bg-white/30"
        onPress={goToLogin}
      >
        <ArrowLeft className="size-5" />
      </Button>

      <Card className="z-10 w-full max-w-md border border-white/20 bg-white/10 shadow-2xl backdrop-blur-xl">
        <CardBody className="p-8">
          <div className="mb-8 text-center">
            <div className="mx-auto mb-4 flex size-16 items-center justify-center rounded-2xl bg-primary-500">
              <span className="text-xl font-bold text-white">{BRAND_INITIALS}</span>
            </div>
            <h1 className="mb-2 text-2xl font-bold text-white">{t('auth.forgotPassword.title')}</h1>
            <p className="text-sm text-white/80">
              {sent ? t('auth.forgotPassword.checkEmail') : t('auth.forgotPassword.subtitle')}
            </p>
          </div>

          {!sent && (
            <div className="space-y-6">
              <Input
                type="email"
                label={t('auth.forgotPassword.email')}
                value={email}
                onValueChange={setEmail}
                startContent={<Mail className="size-4 text-white/60" />}
                classNames={{
                  input: 'text-white placeholder:text-white/60',
                  inputWrapper: 'h-12 bg-white/10 backdrop-blur-md border border-white/20',
                  label: 'text-white/80',
                }}
                isRequired
              />
              <Button
                color="primary"
                size="lg"
                className="w-full bg-primary-600 font-semibold text-white hover:bg-primary-700"
                onPress={handleSubmit}
                isLoading={isLoading}
                isDisabled={!email}
              >
                {t('auth.forgotPassword.sendInstructions')}
              </Button>
            </div>
          )}

          <div className="mt-6 text-center">
            <Link
              className="cursor-pointer text-sm text-white/80 hover:text-white"
              onPress={goToLogin}
            >
              {t('auth.forgotPassword.backToLogin')}
            </Link>
          </div>
        </CardBody>
      </Card>
    </div>
  );
};

export default ForgotPasswordPage;
