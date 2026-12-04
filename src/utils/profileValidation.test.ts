import { validatePasswordStrength, validatePasswordConfirmation } from './profileValidation';

describe('profileValidation', () => {
  describe('validatePasswordStrength', () => {
    it('accepts a strong password', () => {
      const result = validatePasswordStrength('Str0ng!Passw0rd');
      expect(result.isValid).toBe(true);
      expect(result.score).toBe(5);
      expect(result.feedback).toHaveLength(0);
    });

    it('rejects short, single-class passwords with feedback', () => {
      const result = validatePasswordStrength('abc');
      expect(result.isValid).toBe(false);
      expect(result.feedback.length).toBeGreaterThanOrEqual(3);
    });

    it('requires at least 4 of the 5 criteria', () => {
      expect(validatePasswordStrength('Abcdefg1').isValid).toBe(true); // length, upper, lower, digit
      expect(validatePasswordStrength('abcdefgh').isValid).toBe(false); // length, lower only
    });
  });

  describe('validatePasswordConfirmation', () => {
    it('requires confirmation', () => {
      expect(validatePasswordConfirmation('x', '')).toMatch(/confirm/i);
    });
    it('detects mismatches', () => {
      expect(validatePasswordConfirmation('a', 'b')).toMatch(/do not match/i);
    });
    it('returns null when equal', () => {
      expect(validatePasswordConfirmation('a', 'a')).toBeNull();
    });
  });
});
