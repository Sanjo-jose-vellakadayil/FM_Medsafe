import 'dart:convert';

import 'package:googleapis_auth/auth_io.dart';
import 'package:googleapis_auth/googleapis_auth.dart';
import 'package:gsheets/gsheets.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../database/models/ddi_model.dart';
import '../database/models/duc_model.dart';
import '../database/models/pim_model.dart';
import '../database/models/poads_model.dart';
import '../database/models/prkf_model.dart';

import 'secrets.dart';

const _spreedsheetId = '1fALq8Uq2jIoCFRCbtPgIJY0c2aLWyE_b7zKZQ_jXo_A';

final gsheets = GSheets(gcpCredentials1);

late Spreadsheet ss;
bool _isSpreadsheetInitialized = false;

Future<void> initSpreadsheet() async {
  if (!_isSpreadsheetInitialized) {
    ss = await gsheets.spreadsheet(_spreedsheetId);
    _isSpreadsheetInitialized = true;
  }
}

late Database db;

// Future<void> initializeAppData() async {
//   ss = await gsheets.spreadsheet(_spreedsheetId);
//   await fetchAndStoreData();
// }

Future<void> initLocalDatabase() async {
  final directory = await getApplicationDocumentsDirectory();
  final path = join(
    directory.path,
    'local_database7.db',
  ); // Ensure the correct database name

  db = await openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      await db.transaction((txn) async {
        await txn.execute(
          'CREATE TABLE pim (id INTEGER PRIMARY KEY, organ TEXT, drug TEXT, recommendation TEXT, rationale TEXT, qe TEXT, sr TEXT)',
        );
        await txn.execute(
          'CREATE TABLE disease(id INTEGER PRIMARY KEY, organ TEXT, syndrome TEXT, drug TEXT, recommendation TEXT, rationale TEXT, qe TEXT, sr TEXT )',
        );
        await txn.execute(
          'CREATE TABLE drug(id INTEGER PRIMARY KEY, drug TEXT, recommendation TEXT, rationale TEXT, qe TEXT, sr TEXT)',
        );
        await txn.execute(
          'CREATE TABLE kidney(id INTEGER PRIMARY KEY, drug TEXT, medicationClass TEXT, creatine TEXT, recommendation TEXT, rationale TEXT, qe TEXT, sr TEXT)',
        );
        await txn.execute(
          'CREATE TABLE interDrug(id INTEGER PRIMARY KEY, drug1 TEXT, drug2 TEXT, recommendation TEXT, rationale TEXT, qe TEXT, sr TEXT)',
        );
      });
    },
  );
}

Future<void> fetchAndStoreData() async {
  await initSpreadsheet();
  // Ensure DB is initialized
  try {
    if (!db.isOpen) {
      await initLocalDatabase();
    }
  } catch (_) {
    await initLocalDatabase();
  }

  final List<String> sheetTitles = [
    'disease',
    'kidney',
    'drug',
    'interDrug',
    'pim',
  ];

  for (String title in sheetTitles) {
    final sheet = ss.worksheetByTitle(title);
    final List<Map<String, String>>? remoteData =
        await sheet!.values.map.allRows();

    if (remoteData != null && remoteData.isNotEmpty) {
      // Get column names from the first row
      final columns = remoteData.first.keys;

      // Fetch local data
      final List<Map<String, dynamic>> localData = await db.query(title);

      // Extract IDs from remote data
      final Set<String> remoteIds =
          remoteData.map((item) => item['id']!).toSet();

      // Extract IDs from local data
      final Set<int> localIds =
          localData.map((item) => item['id'] as int).toSet();

      // Find IDs to delete (present in local but not in remote)
      final Set<int> idsToDelete = localIds.difference(
        remoteIds.map((id) => int.parse(id)).toSet(),
      );

      // Delete local data if the ID is not in remote data
      for (int id in idsToDelete) {
        await db.delete(title, where: 'id = ?', whereArgs: [id]);
      }

      // Compare and update local database
      for (var remoteItem in remoteData) {
        var localItem = localData.firstWhere(
          (item) => item['id'] == remoteItem['id'],
          orElse: () => <String, dynamic>{},
        );

        if (localItem.isEmpty) {
          // Insert new item
          await db.insert(
            title,
            remoteItem,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        } else {
          // Check if any column value has changed
          bool hasChanged = false;
          for (var column in columns) {
            if (localItem[column] != remoteItem[column]) {
              hasChanged = true;
              break;
            }
          }

          if (hasChanged) {
            // Update existing item
            await db.update(
              title,
              remoteItem,
              where: 'id = ?',
              whereArgs: [remoteItem['id']],
            );
          }
        }
      }
    }
  }
}

Future<bool> isDatabaseEmpty() async {
  final dbpath = join(await getDatabasesPath(), 'local_database7.db');

  bool dbExists = await databaseExists(dbpath);
  if (!dbExists) {
    return true;
  } else {
    return false;
  }
}

Future<String> getLastModifiedTime(String fileId) async {
  final accountCredentials = ServiceAccountCredentials.fromJson(gcpCredentials2);

  final scopes = ['https://www.googleapis.com/auth/drive.metadata.readonly'];
  final authClient = await clientViaServiceAccount(accountCredentials, scopes);
  final response = await authClient.get(
    Uri.parse(
      'https://www.googleapis.com/drive/v3/files/$fileId?fields=modifiedTime',
    ),
  );

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    return data['modifiedTime'];
  } else {
    throw Exception('Failed to fetch last modified time');
  }
}

Future<void> storeLastSyncTime(String lastSyncTime) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('lastSyncTime', lastSyncTime);
}

Future<String?> getLastSyncTime() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('lastSyncTime');
}

Future<bool> isGoogleSheetsUpdated(String fileId) async {
  final lastModifiedTime = await getLastModifiedTime(fileId);
  final lastSyncTime = await getLastSyncTime();

  if (lastSyncTime == null || lastModifiedTime.compareTo(lastSyncTime) > 0) {
    // Update the last sync time
    await storeLastSyncTime(lastModifiedTime);
    return true;
  }
  return false;
}

Future<void> addPimDetail(PimModel value) async {
  await db.transaction((txn) async {
    await txn.rawInsert(
      'INSERT INTO pim (organ, drug, recommendation, rationale, qe, sr)VALUES(?,?,?,?,?,?)',
      [
        value.organ,
        value.drug,
        value.recommendation,
        value.rationale,
        value.qe,
        value.sr,
      ],
    );
  });
}

Future<List<String>> getStringsOfOrgan() async {
  // Execute the query
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT DISTINCT organ FROM pim',
  );
  List<String> stringList = [];

  // Iterate through each map in the query result
  for (var map in queryResult) {
    // Extract the string values from the map and add them to the string list
    map.values.forEach((value) {
      if (value is String) {
        stringList.add(value);
      }
    });
  }

  await Future.delayed(Duration(seconds: 2));
  return stringList;
}

Future<List<String>> getStringsOfDrug(String organName) async {
  // Execute the query
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT drug FROM pim WHERE organ = ?',
    [organName],
  );
  List<String> stringList = [];

  // Iterate through each map in the query result
  for (var map in queryResult) {
    // Extract the string values from the map and add them to the string list
    map.values.forEach((value) {
      if (value is String) {
        stringList.add(value);
      }
    });
  }

  await Future.delayed(Duration(seconds: 2));
  //print(stringList);
  return stringList;
}

Future<Map<String, dynamic>> getDetails(
  String organName,
  String drugName,
) async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT recommendation, rationale, qe, sr FROM pim WHERE organ = ? AND drug = ?',
    [organName, drugName],
  );

  if (queryResult.isNotEmpty) {
    return queryResult.first;
  } else {
    return {};
  }
}

//for displaying the whole table data

Future<List<Map<String, dynamic>>> pimFullData() async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT * FROM pim',
  );
  return queryResult;
}

Future<List<Map<String, dynamic>>> diseaseFullData() async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT * FROM disease',
  );
  return queryResult;
}

Future<List<Map<String, dynamic>>> drugFullData() async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT * FROM drug',
  );
  return queryResult;
}

Future<List<Map<String, dynamic>>> kidneyFullData() async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT * FROM kidney',
  );
  return queryResult;
}

Future<List<Map<String, dynamic>>> interdrugFullData() async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT * FROM interdrug',
  );
  return queryResult;
}

//ddi functions

Future<void> addDdiDetail(DdiModel value) async {
  await db.transaction((txn) async {
    await txn.rawInsert(
      'INSERT INTO interdrug (drug1, drug2, recommendation, rationale, qe, sr)VALUES(?,?,?,?,?,?)',
      [
        value.drug1,
        value.drug2,
        value.recommendation,
        value.rationale,
        value.qe,
        value.sr,
      ],
    );
  });
}

Future<List<String>> getStringsDdiDrug() async {
  // Execute the query
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT DISTINCT drug1 FROM interdrug',
  );
  List<String> stringList = [];

  // Iterate through each map in the query result
  for (var map in queryResult) {
    // Extract the string values from the map and add them to the string list
    map.values.forEach((value) {
      if (value is String) {
        stringList.add(value);
      }
    });
  }

  await Future.delayed(Duration(seconds: 2));
  return stringList;
}

Future<List<String>> getStringsOfDdiDrug2(String drug1) async {
  //print(value.organName);
  // Execute the query
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT drug2 FROM interdrug WHERE drug1 = ?',
    [drug1],
  );
  List<String> stringList = [];

  // Iterate through each map in the query result
  for (var map in queryResult) {
    // Extract the string values from the map and add them to the string list
    map.values.forEach((value) {
      if (value is String) {
        stringList.add(value);
      }
    });
  }

  await Future.delayed(Duration(seconds: 2));
  //print(stringList);
  return stringList;
}

Future<Map<String, dynamic>> getDdiDetails(
  String drugName1,
  String drugName2,
) async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT recommendation, rationale, qe, sr FROM interdrug WHERE drug1 = ? AND drug2 = ?',
    [drugName1, drugName2],
  );

  print(queryResult);

  if (queryResult.isNotEmpty) {
    return queryResult.first;
  } else {
    return {};
  }
}

//disease functions

Future<void> addPoadsDetail(PoadsModel value) async {
  await db.transaction((txn) async {
    await txn.rawInsert(
      'INSERT INTO disease (organ, syndrome, drug, recommendation, rationale, qe, sr)VALUES(?,?,?,?,?,?,?)',
      [
        value.organ,
        value.syndrome,
        value.drug,
        value.recommendation,
        value.rationale,
        value.qe,
        value.sr,
      ],
    );
  });
}

Future<List<String>> getStringsOfPoadsOrgan() async {
  // Execute the query
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT DISTINCT organ FROM disease',
  );
  List<String> stringList = [];

  // Iterate through each map in the query result
  for (var map in queryResult) {
    // Extract the string values from the map and add them to the string list
    map.values.forEach((value) {
      if (value is String) {
        stringList.add(value);
      }
    });
  }

  await Future.delayed(Duration(seconds: 2));
  return stringList;
}

Future<List<String>> getStringsOfPoadsSyndrome(String organ) async {
  //print(value.organName);
  // Execute the query
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT syndrome FROM disease WHERE organ = ?',
    [organ],
  );
  List<String> stringList = [];

  // Iterate through each map in the query result
  for (var map in queryResult) {
    // Extract the string values from the map and add them to the string list
    map.values.forEach((value) {
      if (value is String) {
        stringList.add(value);
      }
    });
  }

  await Future.delayed(Duration(seconds: 2));
  //print(stringList);
  return stringList;
}

Future<Map<String, dynamic>> getPoadsDetails(
  String organ,
  String syndrome,
) async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT drug, recommendation, rationale, qe, sr FROM disease WHERE organ = ? AND syndrome = ?',
    [organ, syndrome],
  );

  if (queryResult.isNotEmpty) {
    return queryResult.first;
  } else {
    return {};
  }
}

//duc functions

Future<void> addDucDetail(DucModel value) async {
  await db.transaction((txn) async {
    await txn.rawInsert(
      'INSERT INTO drug (drug, recommendation, rationale, qe, sr)VALUES(?,?,?,?,?)',
      [value.drug, value.recommendation, value.rationale, value.qe, value.sr],
    );
  });
}

Future<List<String>> getStringsOfDucDrug() async {
  // Execute the query
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT drug FROM drug',
  );
  List<String> stringList = [];

  // Iterate through each map in the query result
  for (var map in queryResult) {
    // Extract the string values from the map and add them to the string list
    map.values.forEach((value) {
      if (value is String) {
        stringList.add(value);
      }
    });
  }

  await Future.delayed(Duration(seconds: 2));
  return stringList;
}

Future<Map<String, dynamic>> getDucDetails(String drugName) async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT recommendation, rationale, qe, sr FROM drug WHERE  drug = ?',
    [drugName],
  );

  if (queryResult.isNotEmpty) {
    return queryResult.first;
  } else {
    return {};
  }
}

//prkf functions

Future<void> addPrkfDetail(PrkfModel value) async {
  await db.transaction((txn) async {
    await txn.rawInsert(
      'INSERT INTO kidney (drug, medicationClass, creatine, recommendation, rationale, qe, sr)VALUES(?,?,?,?,?,?,?,?)',
      [
        value.drug,
        value.medicationClass,
        value.creatine,
        value.recommendation,
        value.rationale,
        value.qe,
        value.sr,
      ],
    );
  });
}

Future<List<String>> getStringsOfPrkfMedication() async {
  // Execute the query
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT drug FROM kidney',
  );
  List<String> stringList = [];

  // Iterate through each map in the query result
  for (var map in queryResult) {
    // Extract the string values from the map and add them to the string list
    map.values.forEach((value) {
      if (value is String) {
        stringList.add(value);
      }
    });
  }

  await Future.delayed(Duration(seconds: 2));
  return stringList;
}

Future<Map<String, dynamic>> gePrkfDetails(String drug) async {
  List<Map<String, dynamic>> queryResult = await db.rawQuery(
    'SELECT medicationClass, creatine, recommendation, rationale, qe, sr FROM kidney WHERE drug = ?',
    [drug],
  );

  if (queryResult.isNotEmpty) {
    return queryResult.first;
  } else {
    return {};
  }
}

Future<void> closeDatabase() async {
  await db.close();
}

Future<void> initializeDatabase() async {}

Future<Map<String, String>?> checkLogin(String email, String password) async {
  await initSpreadsheet();
  final sheet = ss.worksheetByTitle('login');
  if (sheet == null) {
    print("Login sheet not found");
    return null;
  }
  final rows = await sheet.values.map.allRows();
  if (rows == null) return null;

  for (var row in rows) {
    if (row['email'] == email && row['password'] == password) {
      return row;
    }
  }
  return null;
}

Future<String> registerUser(String name, String email, String password) async {
  await initSpreadsheet();
  var sheet = ss.worksheetByTitle('login');
  if (sheet == null) {
    try {
      sheet = await ss.addWorksheet('login');
      await sheet.values.insertRow(1, ['name', 'email', 'password']);
    } catch (e) {
      return 'Error accessing login sheet';
    }
  }

  final rows = await sheet!.values.map.allRows();
  if (rows != null) {
    for (var row in rows) {
      if (row['email'] == email) {
        return 'User already registered';
      }
    }
  } else {
    // Check if headers exist, if not add them.
    // If rows is null, usually means empty or only headers.
    final firstRow = await sheet.values.row(1);
    if (firstRow.isEmpty) {
      await sheet.values.insertRow(1, ['name', 'email', 'password']);
    }
  }

  try {
    await sheet.values.map.appendRow({
      'name': name,
      'email': email,
      'password': password,
    });
    return 'Success';
  } catch (e) {
    return 'Registration failed: $e';
  }
}

Future<void> saveUserSession(String name, String email) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('userName', name);
  await prefs.setString('userEmail', email);
  await prefs.setBool('isLoggedIn', true);
}

Future<Map<String, String>?> getUserSession() async {
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  if (isLoggedIn) {
    final name = prefs.getString('userName');
    final email = prefs.getString('userEmail');
    if (name != null && email != null) {
      return {'name': name, 'email': email};
    }
  }
  return null;
}

Future<void> clearUserSession() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('userName');
  await prefs.remove('userEmail');
  await prefs.setBool('isLoggedIn', false);
}
