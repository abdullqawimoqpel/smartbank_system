import 'package:flutter_test/flutter_test.dart';
import 'package:smartbank_system/domain/entities/bank_account.dart';
import 'package:smartbank_system/domain/entities/currency.dart';
import 'package:smartbank_system/domain/entities/savings_account.dart';
import 'package:smartbank_system/domain/entities/user.dart';
import 'package:smartbank_system/domain/usecases/deposit_usecase.dart';
import 'package:smartbank_system/domain/usecases/withdraw_usecase.dart';
import 'package:smartbank_system/domain/usecases/transfer_usecase.dart';
import 'package:smartbank_system/domain/usecases/display_balance_usecase.dart';
import 'package:smartbank_system/domain/usecases/show_transactions_usecase.dart';
import 'package:smartbank_system/services/currency_service.dart';
import 'package:smartbank_system/services/bank_service.dart';
import 'package:smartbank_system/core/error/result.dart';
import 'helpers/mock_repositories.dart';

void main() {
  group('BankAccount', () {
    late BankAccount account;

    setUp(() {
      account = BankAccount(
        id: 'acc_test_1',
        ownerName: 'Ahmed',
        currency: Currency.USD,
        createdAt: DateTime.now(),
        balance: 1000,
      );
    });

    test('should have correct initial balance', () {
      expect(account.balance, 1000);
    });

    test('deposit increases balance', () {
      account.deposit(500);
      expect(account.balance, 1500);
    });

    test('withdraw decreases balance', () {
      account.withdraw(300);
      expect(account.balance, 700);
    });
  });

  group('SavingsAccount', () {
    late SavingsAccount savings;

    setUp(() {
      savings = SavingsAccount(
        id: 'sav_test_1',
        ownerName: 'Sara',
        currency: Currency.SAR,
        createdAt: DateTime.now(),
        balance: 2000,
        interestRate: 5.0,
      );
    });

    test('calculate expected interest correctly', () {
      expect(savings.calculateExpectedInterest(), 100);
    });

    test('addInterest increases balance', () {
      savings.addInterest();
      expect(savings.balance, 2100);
    });
  });

  group('Use Cases', () {
    late MockAccountRepository accountRepo;
    late MockTransactionRepository transactionRepo;
    late CurrencyService currencyService;

    setUp(() {
      accountRepo = MockAccountRepository();
      transactionRepo = MockTransactionRepository();
      currencyService = CurrencyService();
    });

    test('DepositUseCase executes correctly', () async {
      final useCase = DepositUseCase(accountRepo, transactionRepo);
      final account = BankAccount(
        id: 'acc_1',
        ownerName: 'User',
        currency: Currency.USD,
        createdAt: DateTime.now(),
        balance: 500,
      );
      accountRepo.accounts[account.id] = account;

      final result = await useCase.execute(account, 250);
      expect(result.isSuccess, true);
      expect(account.balance, 750);
      
      final txs = await transactionRepo.getTransactions(account.id);
      expect(txs.dataOrNull!.length, 1);
    });

    test('WithdrawUseCase executes correctly', () async {
      final useCase = WithdrawUseCase(accountRepo, transactionRepo);
      final account = BankAccount(
        id: 'acc_2',
        ownerName: 'User',
        currency: Currency.USD,
        createdAt: DateTime.now(),
        balance: 500,
      );
      accountRepo.accounts[account.id] = account;

      final result = await useCase.execute(account, 200);
      expect(result.isSuccess, true);
      expect(account.balance, 300);
    });

    test('TransferUseCase executes correctly', () async {
      final useCase = TransferUseCase(transactionRepo, currencyService);
      final from = BankAccount(id: 'f', ownerName: 'S', currency: Currency.USD, createdAt: DateTime.now(), balance: 1000);
      final to = BankAccount(id: 't', ownerName: 'R', currency: Currency.USD, createdAt: DateTime.now(), balance: 500);
      accountRepo.accounts['f'] = from;
      accountRepo.accounts['t'] = to;

      final result = await useCase.execute(fromAccount: from, toAccount: to, amount: 300);
      expect(result.isSuccess, true);
      expect(from.balance, 700);
      expect(to.balance, 800);
    });
   group('BankService', () {
    late MockUserRepository userRepo;
    late MockFirebaseAuthService authService;
    late BankService bankService;

    setUp(() {
      userRepo = MockUserRepository();
      authService = MockFirebaseAuthService();
      bankService = BankService(userRepo, authService);
    });

    test('register creates a new user and accounts', () async {
      final result = await bankService.register(
        username: 'test',
        password: 'password',
        email: 'test@example.com',
        accountOwnerName: 'Test User',
        accountCurrency: Currency.USD,
        initialBalance: 1000,
      );

      expect(result.isSuccess, true);
      final user = result.data;
      expect(user.username, 'test');
      expect(user.accounts.length, Currency.values.length);
    });

    test('login returns success for valid credentials', () async {
      await bankService.register(
        username: 'loginuser',
        password: 'correct',
        email: 'l@e.com',
        accountOwnerName: 'User',
        accountCurrency: Currency.USD,
        initialBalance: 100,
      );

      final result = await bankService.login('loginuser', 'correct');
      expect(result.isSuccess, true);
      expect(result.data.username, 'loginuser');
    });

    test('login returns failure for wrong password', () async {
       await bankService.register(
        username: 'puser',
        password: 'correct',
        email: 'p@e.com',
        accountOwnerName: 'User',
        accountCurrency: Currency.USD,
        initialBalance: 100,
      );

      final result = await bankService.login('puser', 'wrong');
      expect(result.isFailure, true);
    });
  });
});
}
