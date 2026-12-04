import {
  calculateBookingPrice,
  calculateHoursBetween,
  calculatePriceRealtime,
} from './priceCalculation';
import type { Property } from '../interfaces';

const property = {
  id: 'p1',
  price: 100,
  cleaning_fee: 20,
  service_fee: 10,
  max_guests: 4,
  currency: 'XOF',
} as unknown as Property;

describe('priceCalculation', () => {
  describe('calculateHoursBetween', () => {
    it('returns 24h for same times on consecutive days', () => {
      const hours = calculateHoursBetween(
        new Date(2026, 0, 1),
        new Date(2026, 0, 2),
        '15:00:00',
        '15:00:00'
      );
      expect(hours).toBe(24);
    });

    it('is negative when checkout is earlier than check-in', () => {
      const hours = calculateHoursBetween(
        new Date(2026, 0, 1),
        new Date(2026, 0, 1),
        '15:00:00',
        '11:00:00'
      );
      expect(hours).toBe(-4);
    });
  });

  describe('calculateBookingPrice', () => {
    it('bills whole nights plus fees and 10% tax by default', () => {
      const result = calculateBookingPrice(
        property,
        new Date(2026, 0, 1),
        new Date(2026, 0, 3),
        '15:00:00',
        '15:00:00',
        2
      );
      expect(result.billingNights).toBe(2);
      expect(result.basePrice).toBe(200);
      expect(result.cleaningFee).toBe(20);
      expect(result.serviceFee).toBe(10);
      expect(result.taxes).toBeCloseTo(23);
      expect(result.totalAmount).toBeCloseTo(253);
      expect(result.minimumChargeApplied).toBe(false);
      expect(result.currency).toBe('XOF');
    });

    it('applies the 24-hour minimum for short stays', () => {
      const result = calculateBookingPrice(
        property,
        new Date(2026, 0, 1),
        new Date(2026, 0, 2),
        '15:00:00',
        '11:00:00',
        1
      );
      expect(result.totalHours).toBe(20);
      expect(result.minimumChargeApplied).toBe(true);
      expect(result.billingNights).toBe(1);
      expect(result.basePrice).toBe(100);
    });

    it('rounds partial days up', () => {
      const result = calculateBookingPrice(
        property,
        new Date(2026, 0, 1),
        new Date(2026, 0, 2),
        '10:00:00',
        '14:00:00',
        1
      );
      expect(result.totalHours).toBe(28);
      expect(result.billingNights).toBe(2);
    });

    it('rejects guest counts above capacity', () => {
      expect(() =>
        calculateBookingPrice(
          property,
          new Date(2026, 0, 1),
          new Date(2026, 0, 3),
          '15:00:00',
          '15:00:00',
          5
        )
      ).toThrow(/exceeds property capacity/);
    });

    it('rejects check-out on or before check-in', () => {
      expect(() =>
        calculateBookingPrice(property, new Date(2026, 0, 3), new Date(2026, 0, 3))
      ).toThrow(/after check-in/);
    });

    it('requires a property', () => {
      expect(() =>
        calculateBookingPrice(
          undefined as unknown as Property,
          new Date(2026, 0, 1),
          new Date(2026, 0, 2)
        )
      ).toThrow(/Property data is required/);
    });
  });

  describe('calculatePriceRealtime', () => {
    it('returns null for incomplete input', () => {
      expect(calculatePriceRealtime(null, null, null, '15:00:00', '11:00:00', 1)).toBeNull();
    });

    it('returns null instead of throwing for invalid ranges', () => {
      const warn = jest.spyOn(console, 'warn').mockImplementation(() => undefined);
      expect(
        calculatePriceRealtime(
          property,
          new Date(2026, 0, 3),
          new Date(2026, 0, 1),
          '15:00:00',
          '11:00:00',
          1
        )
      ).toBeNull();
      warn.mockRestore();
    });
  });
});
