import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/chat_socket_datasource.dart';

final chatSocketDatasourceProvider = Provider<ChatSocketDatasource>((ref) {
  final datasource = ChatSocketDatasource();
  ref.onDispose(datasource.disconnect);
  return datasource;
});
