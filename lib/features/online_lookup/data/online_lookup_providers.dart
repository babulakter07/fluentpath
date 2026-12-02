import 'package:fluentpath/features/online_lookup/data/http_online_dictionary.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

final onlineDictionaryProvider = Provider<OnlineDictionary>(
  (ref) => HttpOnlineDictionary(),
);

/// Opens a web page in the browser or the matching app. False if nothing can.
typedef LinkOpener = Future<bool> Function(Uri uri);

final linkOpenerProvider = Provider<LinkOpener>(
  (ref) => (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  },
);
