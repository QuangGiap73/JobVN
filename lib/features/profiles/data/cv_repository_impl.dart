import 'dart:typed_data';

import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/cv.dart';
import '../domain/cv_repository.dart';
import 'cv_mapper.dart';
import 'cv_remote_data_source.dart';

class CvRepositoryImpl implements CvRepository {
  const CvRepositoryImpl(this._remote, this._tokens);

  final CvRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<CvPage> list() async {
    final token = await _accessToken();
    return CvMapper.page(await _remote.list(token));
  }

  @override
  Future<CvItem> upload({
    required String name,
    required String contentType,
    required Uint8List bytes,
    required void Function(double progress) onProgress,
  }) async {
    final token = await _accessToken();
    final ticket = CvMapper.ticket(
      await _remote.createUploadTicket(
        token,
        contentType: contentType,
        size: bytes.length,
      ),
    );
    await _remote.uploadBytes(
      ticket.uploadUrl,
      bytes,
      ticket.headers,
      (sent, total) => onProgress(total <= 0 ? 0 : sent / total),
    );
    return CvMapper.item(
      await _remote.add(token, fileKey: ticket.fileKey, name: name),
    );
  }

  @override
  Future<CvItem> rename(String id, String name) async =>
      CvMapper.item(await _remote.rename(await _accessToken(), id, name));

  @override
  Future<void> delete(String id) async =>
      _remote.delete(await _accessToken(), id);

  @override
  Future<Uri> downloadUri(String id) async {
    final json = await _remote.downloadUrl(await _accessToken(), id);
    final uri = Uri.tryParse(json['url']?.toString() ?? '');
    if (uri == null) {
      throw const AppException(message: 'Liên kết tải CV không hợp lệ.');
    }
    return uri;
  }

  Future<String> _accessToken() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    return tokens.accessToken;
  }
}
