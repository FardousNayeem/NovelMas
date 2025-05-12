import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:html/dom.dart';

class SearchUtils {
  static Future<List<String>> searchLinks(String url) async {
    List<String> links = [];

    try {
      if (!url.startsWith('http')) {
        url = 'https://$url';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        Document document = parser.parse(response.body);
        final elements = document.querySelectorAll('a');

        for (var element in elements) {
          final href = element.attributes['href'];
          if (href != null && href.isNotEmpty) {
            links.add(href);
          }
        }
      } else {
        print('Failed to load page: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching links: $e');
    }

    return links;
  }
}
