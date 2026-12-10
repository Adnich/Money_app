import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_app/blocs/transaction/transaction_bloc.dart';
import 'package:money_app/blocs/transaction/transaction_event.dart';
import 'package:money_app/blocs/transaction/transaction_state.dart';
import 'package:money_app/models/transaction_model.dart';
import 'package:money_app/screens/topup_screen.dart';

TransactionModel transaction(String id, TransactionType type, double amount) {
  return TransactionModel(
    id: id,
    name: id,
    amount: amount,
    type: type,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

Future<TransactionState> dispatch(
  TransactionBloc bloc,
  TransactionEvent event,
) {
  final state = bloc.stream.first;
  bloc.add(event);
  return state;
}

void main() {
  test('top-ups increase the simulated balance and payments reduce it', () async {
    final bloc = TransactionBloc();
    addTearDown(bloc.close);
    final topUp = transaction('Top Up', TransactionType.topup, 25.50);
    final payment = transaction('Demo books', TransactionType.payment, 7.25);

    final credited = await dispatch(bloc, AddTransaction(topUp));
    final debited = await dispatch(bloc, AddTransaction(payment));

    expect(credited.balance, 25.50);
    expect(credited.transactions, [topUp]);
    expect(debited.balance, 18.25);
    expect(debited.transactions, [topUp, payment]);
  });

  test('transaction history and balance reload from a reopened Hive box', () async {
    final directory = await Directory.systemTemp.createTemp('money_app_test_');
    Hive.init(directory.path);
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(TransactionModelAdapter());
    addTearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });
    final firstBox = await Hive.openBox<TransactionModel>('transactions');
    await firstBox.addAll([
      transaction('Top Up', TransactionType.topup, 25.50),
      transaction('Demo books', TransactionType.payment, 7.25),
    ]);
    await firstBox.close();
    await Hive.openBox<TransactionModel>('transactions');
    final bloc = TransactionBloc();
    addTearDown(bloc.close);

    final state = await dispatch(bloc, LoadTransactions());

    expect(state.transactions.map((item) => item.name), ['Top Up', 'Demo books']);
    expect(state.transactions.map((item) => item.type), [
      TransactionType.topup,
      TransactionType.payment,
    ]);
    expect(state.balance, 18.25);
  });

  testWidgets('top-up amount stays disabled until the user enters a positive value',
      (tester) async {
    tester.view.physicalSize = const Size(420, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: TopUpScreen()));
    final next = find.widgetWithText(ElevatedButton, 'Next');

    expect(tester.widget<ElevatedButton>(next).onPressed, isNull);
    await tester.tap(find.text('0'));
    await tester.pump();
    expect(tester.widget<ElevatedButton>(next).onPressed, isNull);

    for (final key in ['2', '5', '.', '5', '.', '0']) {
      await tester.tap(find.text(key));
      await tester.pump();
    }

    expect(find.text('£25.50'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(next).onPressed, isNotNull);
  });
}
