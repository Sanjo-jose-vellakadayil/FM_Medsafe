import 'dart:convert';
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:googleapis_auth/auth_io.dart';
import 'package:flutter/services.dart' show rootBundle;

class GoogleSheetsHelper {
  static const _scopes = [sheets.SheetsApi.spreadsheetsScope];

  final String _spreadsheetId;
  final String _credentialsFile;

  GoogleSheetsHelper(this._spreadsheetId, this._credentialsFile);

  Future<Map<String, dynamic>> _getCredentials() async {
    String jsonString = await rootBundle.loadString(_credentialsFile);
    return json.decode(jsonString);
  }

  Future<sheets.SheetsApi> _getSheetsApi() async {
    var credentials = await _getCredentials();
    var accountCredentials = ServiceAccountCredentials.fromJson(credentials);
    var client = await clientViaServiceAccount(accountCredentials, _scopes);
    return sheets.SheetsApi(client);
  }

  Future<List<Map<String, String>>> getRows(
      String sheetName, String range) async {
    var api = await _getSheetsApi();
    var response =
        await api.spreadsheets.values.get(_spreadsheetId, '$sheetName!$range');
    List<Map<String, String>> rows = [];
    for (var row in response.values ?? []) {
      if (row.length < 2) continue;
      rows.add({'email': row[0], 'password': row[1]});
    }
    return rows;
  }

  Future<void> appendRow(
      String sheetName, List<String> row, String range) async {
    var api = await _getSheetsApi();
    await api.spreadsheets.values.append(
      sheets.ValueRange(values: [row]),
      _spreadsheetId,
      '$sheetName!$range',
      valueInputOption: 'RAW',
    );
  }

  Future<void> updateRow(
      String sheetName, List<String> row, String range) async {
    var api = await _getSheetsApi();
    await api.spreadsheets.values.update(
      sheets.ValueRange(values: [row]),
      _spreadsheetId,
      '$sheetName!$range',
      valueInputOption: 'RAW',
    );
  }
}
