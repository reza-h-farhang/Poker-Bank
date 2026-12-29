import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// File name of the live local database.
const String pokerBankDatabaseFileName = 'poker_bank.db';

/// Resolves the private application-support path for the live database.
Future<String> resolvePokerBankDatabasePath() async {
  final directory = await getApplicationSupportDirectory();
  return p.join(directory.path, pokerBankDatabaseFileName);
}
