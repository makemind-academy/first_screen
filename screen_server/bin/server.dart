import 'dart:convert';
import 'dart:io';

import 'package:mcp_server/mcp_server.dart';

/// screen_server — the screen is a file this process hands out.
///
/// There is no client build in this sample. The screen lives at
/// `../ui/screen.json` and is served as the resource `ui://app`. Whoever
/// connects reads it and draws it. Change the file, reconnect, and the app
/// is different — nothing was compiled, signed or installed.
///
/// The state behind that screen lives here too, which is the point of the
/// second half: the number on the display is the counter's number, not a copy
/// the client is keeping.
void main(List<String> args) async {
  // Relative paths below are the server folder's, wherever the server is started from.
  Directory.current = File.fromUri(Platform.script).parent.parent;
  const config = McpServerConfig(
    name: 'Front Desk',
    version: '1.0.1',
    capabilities: ServerCapabilities(
      tools: ToolsCapability(listChanged: true),
      resources: ResourcesCapability(listChanged: true, subscribe: true),
    ),
  );
  final server = McpServer.createServer(config);
  DeskServer(server).register();
  final transport = McpServer.createStdioTransport().get();
  server.connect(transport);
  // A stdio server lives as long as its client: when the client closes
  // the connection, the process ends with it.
  await transport.onClose;
  exit(0);
}

class DeskServer {
  DeskServer(this.server);

  final Server server;

  /// Read fresh on every request, deliberately. A screen cached at boot is a
  /// screen you have to restart the server to change, and then the thing this
  /// sample claims — edit the file, get a new app — stops being true.
  static const _screenPath = '../ui/screen.json';

  var _now = 41;
  var _issued = 41;

  void register() {
    server.addResource(
      uri: 'ui://app',
      name: 'Front Desk screen',
      description: 'The screen definition, served as a file',
      mimeType: 'application/json',
      handler: (uri, params) async => ReadResourceResult(contents: [
        ResourceContentInfo(
          uri: 'ui://app',
          mimeType: 'application/json',
          text: File(_screenPath).readAsStringSync(),
        )
      ]),
    );

    server.addTool(
      name: 'queue.state',
      description: 'The number being served, and how many are waiting',
      inputSchema: const {'type': 'object', 'properties': {}},
      handler: (args) async => _state(),
    );

    server.addTool(
      name: 'queue.next',
      description: 'Call the next number',
      inputSchema: const {'type': 'object', 'properties': {}},
      handler: (args) async {
        // The counter refuses to pass the last ticket it issued. Without this
        // the display runs ahead of the room and calls numbers nobody holds.
        if (_now >= _issued) return _state(notice: 'nobody is waiting');
        _now++;
        return _state(notice: 'called $_now');
      },
    );

    server.addTool(
      name: 'queue.take',
      description: 'Issue a ticket',
      inputSchema: const {'type': 'object', 'properties': {}},
      handler: (args) async {
        _issued++;
        return _state(notice: 'ticket $_issued');
      },
    );
  }

  CallToolResult _state({String notice = ''}) => CallToolResult(content: [
        TextContent(
          text: jsonEncode({
            'now': '$_now',
            'issued': '$_issued',
            'waiting': _issued - _now,
            'notice': notice,
          }),
        )
      ]);
}
