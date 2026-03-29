import '../entities/virtual_card.dart';
import '../../core/error/result.dart';

abstract class CardRepository {
  Future<Result<void>> saveCard(VirtualCard card);
  Future<Result<void>> saveCardEntity(VirtualCard card);
  Future<Result<VirtualCard?>> getCard(String cardId);
  Future<Result<VirtualCard?>> getCardById(String cardId);
  Future<Result<List<VirtualCard>>> getCardsByAccountId(String accountId);
  Future<Result<void>> updateCardStatus(String cardId, String status);
  Future<Result<void>> updateCardPin(String cardId, String newPin);
}
