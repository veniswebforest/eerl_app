import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';

/// The registration form's own checks, against the limits in the docs.
void main() {
  final today = DateTime(2026, 11, 27);
  late IecSourceDraft form;
  setUp(() => form = IecSourceDraft(today: today));
  tearDown(() => form.dispose());

  test('an email is checked only when there is one', () {
    for (final (text, wrong) in [
      ('', false),
      ('a@b.in', false),
      ('owner.name@shop.co.in', false),
      ('owner', true),
      ('owner@', true),
      ('owner@shop', true),
      ('a b@c.in', true),
    ]) {
      form.email.text = text;
      expect(form.emailInvalid, wrong, reason: text);
    }
  });

  test('GSTIN and PAN: their shape, and that they belong together', () {
    expect(form.documentsValid, isTrue);
    for (final text in [
      '24ABCDE1234F1Z',
      'ABCDE1234F1Z524',
      '24abcde1234f1z5',
    ]) {
      form.gstin.text = text;
      expect(form.gstinInvalid, isTrue, reason: text);
      expect(form.documentsValid, isFalse, reason: text);
    }
    form.gstin.text = '24ABCDE1234F1Z5';
    expect(form.documentsValid, isTrue);
    form.pan.text = 'ABCDE123';
    expect(form.panInvalid, isTrue);
    form.pan.text = 'ZZZZZ1234F';
    expect(form.gstinPanMismatch, isTrue);
    expect(form.documentsValid, isFalse);
    form.pan.text = 'ABCDE1234F';
    expect(form.documentsValid, isTrue);
  });

  test('UPI, account number and IFSC', () {
    for (final (text, wrong) in [
      ('qa@', true),
      ('qa', true),
      ('@upi', true),
      ('name.1@okbank', false),
    ]) {
      form.upiId.text = text;
      expect(form.upiInvalid, wrong, reason: text);
    }
    for (final (text, wrong) in [
      ('12345', true),
      ('123456', false),
      ('1' * 20, false),
      ('1' * 21, true),
    ]) {
      form.accountNumber.text = text;
      expect(form.accountInvalid, wrong, reason: text);
    }
    for (final (text, wrong) in [
      ('SBIN0001234', false),
      ('SBIN1001234', true),
      ('SBIN000123', true),
    ]) {
      form.ifsc.text = text;
      expect(form.ifscInvalid, wrong, reason: text);
    }
  });

  test('a rate is over 0 and at most 10,000; an amount up to 1 crore', () {
    form
      ..payment = IecPaymentType.perKg
      ..payWhen = IecPayWhen.monday
      ..method = IecPayMethod.cash;
    for (final (text, ok) in [
      ('', false),
      ('0', false),
      ('1.2.3', false),
      ('0.5', true),
      ('10000', true),
      ('10000.01', false),
    ]) {
      form.rate.text = text;
      expect(form.paymentComplete, ok, reason: text);
    }
    form.payment = IecPaymentType.fixed;
    form.amount.text = '10000000';
    expect(form.paymentComplete, isTrue);
    form.amount.text = '10000001';
    expect(form.paymentComplete, isFalse);
  });

  test('a start in the past is refused, e.g. when sent again later', () {
    form.startsOn = today;
    expect(form.startPassed, isFalse);
    form.startsOn = DateTime(2026, 11, 26);
    expect(form.startPassed, isTrue);
  });

  test('a custom time window ends after it starts', () {
    form.window = IecTimeWindow.custom;
    expect(form.windowInvalid, isFalse);
    form
      ..windowFrom = const TimeOfDay(hour: 10, minute: 0)
      ..windowTo = const TimeOfDay(hour: 10, minute: 0);
    expect(form.windowInvalid, isTrue);
    form.windowTo = const TimeOfDay(hour: 11, minute: 0);
    expect(form.windowInvalid, isFalse);
  });

  test('what the visit wrote down comes along with the lead', () {
    final lead = IecVisitsMockData.visits.leads.first;
    final from = IecSourceDraft(
      today: today,
      lead: lead,
      options: const IecSourceOptions(
        categories: [(id: 'k1', name: 'Hotel')],
        areas: [(id: 'a1', name: 'Adajan')],
        warehouses: [],
        items: [],
      ),
    );
    addTearDown(from.dispose);
    expect(from.address, lead.address);
    expect(from.mobile.text, hasLength(10));
  });
}
