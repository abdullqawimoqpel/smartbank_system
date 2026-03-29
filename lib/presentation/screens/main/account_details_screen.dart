import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/account_provider.dart';
import '../../../domain/entities/savings_account.dart';
import '../../../core/localization/app_localizations.dart';
import '../../theme/responsive.dart';

class AccountDetailsScreen extends StatelessWidget {
  const AccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final account = accountProvider.account;

    if (account == null) {
      return Scaffold(body: Center(child: Text(AppLocalizations.of(context)!.translate('no_account_found'))));
    }

    final isCompact = Responsive.isCompact(context);
    final padding = isCompact ? 12.0 : 16.0;

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.translate('account_info'))),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(isCompact ? 12.0 : 16.0),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(AppLocalizations.of(context)!.translate('account_owner')),
                      subtitle: Text(account.ownerName, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.numbers),
                      title: Text(AppLocalizations.of(context)!.translate('account_number')),
                      subtitle: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(account.id),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.monetization_on),
                      title: Text(AppLocalizations.of(context)!.translate('currency')),
                      subtitle: Text(
                        '${account.currency.name} (${account.currency.symbol})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: Text(AppLocalizations.of(context)!.translate('creation_date')),
                      subtitle: Text('${account.createdAt.day}/${account.createdAt.month}/${account.createdAt.year}'),
                    ),
                    if (account is SavingsAccount) ...[
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.percent),
                        title: Text(AppLocalizations.of(context)!.translate('interest_rate')),
                        subtitle: Text('${account.interestRate}%'),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            account.addInterest();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(AppLocalizations.of(context)!.translate('interest_added_success'))),
                            );
                          },
                          icon: const Icon(Icons.add_chart),
                          label: Text(AppLocalizations.of(context)!.translate('add_interest')),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
