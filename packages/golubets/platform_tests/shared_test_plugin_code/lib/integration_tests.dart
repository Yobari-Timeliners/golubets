// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// ignore_for_file: unused_local_variable

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'event_test_types.dart';
import 'generated.dart';
import 'native_interop_integration_tests.dart'
    as ffi_tests
    show TargetGenerator, runPigeonNativeInteropIntegrationTests;
import 'proxy_api_integration_tests.dart';
import 'src/generated/generics_tests.gen.dart';
import 'src/generated/kotlin_nested_sealed_tests.gen.dart';
import 'test_types.dart';

/// Possible host languages that test can target.
enum TargetGenerator {
  /// The Windows C++ generator.
  cpp,

  /// The Linux GObject generator.
  gobject,

  /// The Android Java generator.
  java,

  /// The Android Kotlin generator.
  kotlin,

  /// The iOS Objective-C generator.
  objc,

  /// The iOS or macOS Swift generator.
  swift,
}

/// Host languages that support generating Proxy APIs.
const Set<TargetGenerator> proxyApiSupportedLanguages = <TargetGenerator>{
  TargetGenerator.kotlin,
  TargetGenerator.swift,
};

/// Sets up and runs the integration tests.
void runPigeonIntegrationTests(TargetGenerator targetGenerator) {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  runProxyApiIntegrationTests(targetGenerator);

  if (targetGenerator == TargetGenerator.kotlin || targetGenerator == TargetGenerator.swift) {
    ffi_tests.runPigeonNativeInteropIntegrationTests(
      targetGenerator == TargetGenerator.kotlin
          ? ffi_tests.TargetGenerator.kotlin
          : ffi_tests.TargetGenerator.swift,
    );
  }

  group('Host Callback API tests', () {
    testWidgets('noop callback works', (WidgetTester _) async {
      final api = HostCallbackCoreApi();
      expect(api.noop(), completes);
    });

    testWidgets('echoString callback works', (WidgetTester _) async {
      final api = HostCallbackCoreApi();
      final String result = await api.echoString('hello');
      expect(result, 'hello');
    });

    testWidgets('echoAllTypes callback works', (WidgetTester _) async {
      final api = HostCallbackCoreApi();
      final AllTypes echoObject = await api.echoAllTypes(genericAllTypes);
      expect(echoObject, genericAllTypes);
    });

    testWidgets('echoNullableString callback works', (WidgetTester _) async {
      final api = HostCallbackCoreApi();
      final String? result = await api.echoNullableString('hello');
      expect(result, 'hello');
    });

    testWidgets('throwError callback works', (WidgetTester _) async {
      final api = HostCallbackCoreApi();
      expect(
        () async => api.throwError(),
        throwsA(
          isA<PlatformException>()
              .having((PlatformException e) => e.code, 'code', 'code')
              .having((PlatformException e) => e.message, 'message', 'message')
              .having((PlatformException e) => e.details, 'details', 'details'),
        ),
      );
    });

    testWidgets('throwErrorFromVoid callback works', (WidgetTester _) async {
      final api = HostCallbackCoreApi();
      expect(
        () async => api.throwErrorFromVoid(),
        throwsA(
          isA<PlatformException>()
              .having((PlatformException e) => e.code, 'code', 'code')
              .having((PlatformException e) => e.message, 'message', 'message')
              .having((PlatformException e) => e.details, 'details', 'details'),
        ),
      );
    });

    testWidgets('taskQueueIsBackgroundThread callback works', (WidgetTester _) async {
      final api = HostCallbackCoreApi();
      final bool taskQueuesSupported =
          defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS;
      expect(await api.taskQueueIsBackgroundThread(), taskQueuesSupported);
    });
  });

  group('Host sync API tests', () {
    testWidgets('basic void->void call works', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(api.noop(), completes);
    });

    testWidgets('all datatypes serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final AllTypes echoObject = await api.echoAllTypes(genericAllTypes);
      expect(echoObject, genericAllTypes);
    });

    testWidgets('all nullable datatypes serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final AllNullableTypes? echoObject = await api.echoAllNullableTypes(
        recursiveAllNullableTypes,
      );

      expect(echoObject, recursiveAllNullableTypes);
    });

    testWidgets('all null datatypes serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final allTypesNull = AllNullableTypes();

      final AllNullableTypes? echoNullFilledClass = await api.echoAllNullableTypes(allTypesNull);
      expect(allTypesNull, echoNullFilledClass);
    });

    testWidgets('Classes with list of null serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final listTypes = AllNullableTypes(list: <String?>['String', null]);

      final AllNullableTypes? echoNullFilledClass = await api.echoAllNullableTypes(listTypes);

      expect(listTypes, echoNullFilledClass);
    });

    testWidgets('Classes with map of null serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final listTypes = AllNullableTypes(map: <String?, String?>{'String': 'string', 'null': null});

      final AllNullableTypes? echoNullFilledClass = await api.echoAllNullableTypes(listTypes);

      expect(listTypes, echoNullFilledClass);
    });

    testWidgets('all nullable datatypes without recursion serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final AllNullableTypesWithoutRecursion? echoObject = await api
          .echoAllNullableTypesWithoutRecursion(genericAllNullableTypesWithoutRecursion);

      expect(echoObject, genericAllNullableTypesWithoutRecursion);
    });

    testWidgets('all null datatypes without recursion serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final allTypesNull = AllNullableTypesWithoutRecursion();

      final AllNullableTypesWithoutRecursion? echoNullFilledClass = await api
          .echoAllNullableTypesWithoutRecursion(allTypesNull);
      expect(allTypesNull, echoNullFilledClass);
    });

    testWidgets('Classes without recursion with list of null serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final listTypes = AllNullableTypesWithoutRecursion(list: <String?>['String', null]);

      final AllNullableTypesWithoutRecursion? echoNullFilledClass = await api
          .echoAllNullableTypesWithoutRecursion(listTypes);

      expect(listTypes, echoNullFilledClass);
    });

    testWidgets('Classes without recursion with map of null serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final listTypes = AllNullableTypesWithoutRecursion(
        map: <String?, String?>{'String': 'string', 'null': null},
      );

      final AllNullableTypesWithoutRecursion? echoNullFilledClass = await api
          .echoAllNullableTypesWithoutRecursion(listTypes);

      expect(listTypes, echoNullFilledClass);
    });

    testWidgets('errors are returned correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(() async {
        await api.throwError();
      }, throwsA(isA<PlatformException>()));
    });

    testWidgets('errors are returned from void methods correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(() async {
        await api.throwErrorFromVoid();
      }, throwsA(isA<PlatformException>()));
    });

    testWidgets('flutter errors are returned correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(
        () => api.throwFlutterError(),
        throwsA(
          (dynamic e) =>
              e is PlatformException &&
              e.code == 'code' &&
              e.message == 'message' &&
              e.details == 'details',
        ),
      );
    });

    testWidgets('nested objects can be sent correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final AllClassesWrapper classWrapper = classWrapperMaker();
      final String? receivedString = await api.extractNestedNullableString(classWrapper);
      expect(receivedString, classWrapper.allNullableTypes.aNullableString);
    });

    testWidgets('nested objects can be received correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentString = 'Some string';
      final AllClassesWrapper receivedObject = await api.createNestedNullableString(sentString);
      expect(receivedObject.allNullableTypes.aNullableString, sentString);
    });

    testWidgets('nested classes can serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final AllClassesWrapper classWrapper = classWrapperMaker();

      final AllClassesWrapper receivedClassWrapper = await api.echoClassWrapper(classWrapper);
      expect(classWrapper, receivedClassWrapper);
    });

    testWidgets('nested null classes can serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final AllClassesWrapper classWrapper = classWrapperMaker();

      classWrapper.allTypes = null;

      final AllClassesWrapper receivedClassWrapper = await api.echoClassWrapper(classWrapper);
      expect(classWrapper, receivedClassWrapper);
    });

    testWidgets('Arguments of multiple types serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      const aNullableString = 'this is a String';
      const aNullableBool = false;
      const int aNullableInt = regularInt;

      final AllNullableTypes echoObject = await api.sendMultipleNullableTypes(
        aNullableBool,
        aNullableInt,
        aNullableString,
      );
      expect(echoObject.aNullableInt, aNullableInt);
      expect(echoObject.aNullableBool, aNullableBool);
      expect(echoObject.aNullableString, aNullableString);
    });

    testWidgets('Arguments of multiple null types serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final AllNullableTypes echoNullFilledClass = await api.sendMultipleNullableTypes(
        null,
        null,
        null,
      );
      expect(echoNullFilledClass.aNullableInt, null);
      expect(echoNullFilledClass.aNullableBool, null);
      expect(echoNullFilledClass.aNullableString, null);
    });

    testWidgets(
      'Arguments of multiple types serialize and deserialize correctly (WithoutRecursion)',
      (WidgetTester _) async {
        final api = HostIntegrationCoreApi();
        const aNullableString = 'this is a String';
        const aNullableBool = false;
        const int aNullableInt = regularInt;

        final AllNullableTypesWithoutRecursion echoObject = await api
            .sendMultipleNullableTypesWithoutRecursion(
              aNullableBool,
              aNullableInt,
              aNullableString,
            );
        expect(echoObject.aNullableInt, aNullableInt);
        expect(echoObject.aNullableBool, aNullableBool);
        expect(echoObject.aNullableString, aNullableString);
      },
    );

    testWidgets(
      'Arguments of multiple null types serialize and deserialize correctly (WithoutRecursion)',
      (WidgetTester _) async {
        final api = HostIntegrationCoreApi();

        final AllNullableTypesWithoutRecursion echoNullFilledClass = await api
            .sendMultipleNullableTypesWithoutRecursion(null, null, null);
        expect(echoNullFilledClass.aNullableInt, null);
        expect(echoNullFilledClass.aNullableBool, null);
        expect(echoNullFilledClass.aNullableString, null);
      },
    );

    testWidgets('Int serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      const int sentInt = regularInt;
      final int receivedInt = await api.echoInt(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('Int64 serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentInt = biggerThanBigInt;
      final int receivedInt = await api.echoInt(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('Doubles serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentDouble = 2.0694;
      final double receivedDouble = await api.echoDouble(sentDouble);
      expect(receivedDouble, sentDouble);
    });

    testWidgets('booleans serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      for (final sentBool in <bool>[true, false]) {
        final bool receivedBool = await api.echoBool(sentBool);
        expect(receivedBool, sentBool);
      }
    });

    testWidgets('strings serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      const sentString = 'default';
      final String receivedString = await api.echoString(sentString);
      expect(receivedString, sentString);
    });

    testWidgets('Uint8List serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final data = <int>[102, 111, 114, 116, 121, 45, 116, 119, 111, 0];
      final sentUint8List = Uint8List.fromList(data);
      final Uint8List receivedUint8List = await api.echoUint8List(sentUint8List);
      expect(receivedUint8List, sentUint8List);
    });

    testWidgets('strings as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      const Object sentString = "I'm a computer";
      final Object receivedString = await api.echoObject(sentString);
      expect(receivedString, sentString);
    });

    testWidgets('integers as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const Object sentInt = regularInt;
      final Object receivedInt = await api.echoObject(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('booleans as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const Object sentBool = true;
      final Object receivedBool = await api.echoObject(sentBool);
      expect(receivedBool, sentBool);
    });

    testWidgets('double as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const Object sentDouble = 2.0694;
      final Object receivedDouble = await api.echoObject(sentDouble);
      expect(receivedDouble, sentDouble);

      const Object sentWholeDouble = 3.0;
      final Object receivedWholeDouble = await api.echoObject(sentWholeDouble);
      expect(receivedWholeDouble, isA<double>());
      expect(receivedWholeDouble, sentWholeDouble);
    });

    testWidgets('Uint8List as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final Object sentUint8List = Uint8List.fromList(<int>[1, 2, 3]);
      final Object receivedUint8List = await api.echoObject(sentUint8List);
      expect(receivedUint8List, sentUint8List);
    });

    testWidgets('Int32List as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final Object sentInt32List = Int32List.fromList(<int>[1, 2, 3]);
      final Object receivedInt32List = await api.echoObject(sentInt32List);
      expect(receivedInt32List, sentInt32List);
    });

    testWidgets('Int64List as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final Object sentInt64List = Int64List.fromList(<int>[1, 2, 3]);
      final Object receivedInt64List = await api.echoObject(sentInt64List);
      expect(receivedInt64List, sentInt64List);
    });

    testWidgets('class as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final Object receivedClass = await api.echoObject(genericAllNullableTypesWithoutRecursion);
      expect(receivedClass, genericAllNullableTypesWithoutRecursion);
    });

    testWidgets('Float64List as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final Object sentFloat64List = Float64List.fromList(<double>[1.0, 2.0, 3.0]);
      final Object receivedFloat64List = await api.echoObject(sentFloat64List);
      expect(receivedFloat64List, sentFloat64List);
    });

    testWidgets('List as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final Object receivedList = await api.echoObject(list);
      expect(receivedList, list);
    });

    testWidgets('Map as generic Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final Object receivedMap = await api.echoObject(map);
      expect(receivedMap, map);
    });

    testWidgets('lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<Object?> echoObject = await api.echoList(list);
      expect(listEquals(echoObject, list), true);
    });

    testWidgets('enum lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum?> echoObject = await api.echoEnumList(enumList);
      expect(listEquals(echoObject, enumList), true);
    });

    testWidgets('class lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes?> echoObject = await api.echoClassList(allNullableTypesList);
      for (final (int index, AllNullableTypes? value) in echoObject.indexed) {
        expect(value, allNullableTypesList[index]);
      }
    });

    testWidgets('NonNull enum lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum> echoObject = await api.echoNonNullEnumList(nonNullEnumList);
      expect(listEquals(echoObject, nonNullEnumList), true);
    });

    testWidgets('NonNull class lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes> echoObject = await api.echoNonNullClassList(
        nonNullAllNullableTypesList,
      );
      for (final (int index, AllNullableTypes value) in echoObject.indexed) {
        expect(value, nonNullAllNullableTypesList[index]);
      }
    });

    testWidgets('maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<Object?, Object?> echoObject = await api.echoMap(map);
      expect(mapEquals(echoObject, map), true);
    });

    testWidgets('string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<String?, String?> echoObject = await api.echoStringMap(stringMap);
      expect(mapEquals(echoObject, stringMap), true);
    });

    testWidgets('int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, int?> echoObject = await api.echoIntMap(intMap);
      expect(mapEquals(echoObject, intMap), true);
    });

    testWidgets('enum maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum?, AnEnum?> echoObject = await api.echoEnumMap(enumMap);
      expect(mapEquals(echoObject, enumMap), true);
    });

    testWidgets('class maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, AllNullableTypes?> echoObject = await api.echoClassMap(allNullableTypesMap);
      for (final MapEntry<int?, AllNullableTypes?> entry in echoObject.entries) {
        expect(entry.value, allNullableTypesMap[entry.key]);
      }
    });

    testWidgets('NonNull string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<String, String> echoObject = await api.echoNonNullStringMap(nonNullStringMap);
      expect(mapEquals(echoObject, nonNullStringMap), true);
    });

    testWidgets('NonNull int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int, int> echoObject = await api.echoNonNullIntMap(nonNullIntMap);
      expect(mapEquals(echoObject, nonNullIntMap), true);
    });

    testWidgets('NonNull enum maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum, AnEnum> echoObject = await api.echoNonNullEnumMap(nonNullEnumMap);
      expect(mapEquals(echoObject, nonNullEnumMap), true);
    });

    testWidgets('NonNull class maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int, AllNullableTypes> echoObject = await api.echoNonNullClassMap(
        nonNullAllNullableTypesMap,
      );
      for (final MapEntry<int, AllNullableTypes> entry in echoObject.entries) {
        expect(entry.value, nonNullAllNullableTypesMap[entry.key]);
      }
    });

    testWidgets('enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.two;
      final AnEnum receivedEnum = await api.echoEnum(sentEnum);
      expect(receivedEnum, sentEnum);
    });

    testWidgets('enums serialize and deserialize correctly (again)', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnotherEnum sentEnum = AnotherEnum.justInCase;
      final AnotherEnum receivedEnum = await api.echoAnotherEnum(sentEnum);
      expect(receivedEnum, sentEnum);
    });

    testWidgets('multi word enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.fortyTwo;
      final AnEnum receivedEnum = await api.echoEnum(sentEnum);
      expect(receivedEnum, sentEnum);
    });

    testWidgets('required named parameter', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      // This number corresponds with the default value of this method.
      const int sentInt = regularInt;
      final int receivedInt = await api.echoRequiredInt(anInt: sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('optional default parameter no arg', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      // This number corresponds with the default value of this method.
      const sentDouble = 3.14;
      final double receivedDouble = await api.echoOptionalDefaultDouble();
      expect(receivedDouble, sentDouble);
    });

    testWidgets('optional default parameter with arg', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentDouble = 3.15;
      final double receivedDouble = await api.echoOptionalDefaultDouble(sentDouble);
      expect(receivedDouble, sentDouble);
    });

    testWidgets('named default parameter no arg', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      // This string corresponds with the default value of this method.
      const sentString = 'default';
      final String receivedString = await api.echoNamedDefaultString();
      expect(receivedString, sentString);
    });

    testWidgets('named default parameter with arg', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      // This string corresponds with the default value of this method.
      const sentString = 'notDefault';
      final String receivedString = await api.echoNamedDefaultString(aString: sentString);
      expect(receivedString, sentString);
    });

    testWidgets('Nullable Int serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentInt = regularInt;
      final int? receivedInt = await api.echoNullableInt(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('Nullable Int64 serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentInt = biggerThanBigInt;
      final int? receivedInt = await api.echoNullableInt(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('Null Ints serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final int? receivedNullInt = await api.echoNullableInt(null);
      expect(receivedNullInt, null);
    });

    testWidgets('Nullable Doubles serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentDouble = 2.0694;
      final double? receivedDouble = await api.echoNullableDouble(sentDouble);
      expect(receivedDouble, sentDouble);
    });

    testWidgets('Null Doubles serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final double? receivedNullDouble = await api.echoNullableDouble(null);
      expect(receivedNullDouble, null);
    });

    testWidgets('Nullable booleans serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      for (final sentBool in <bool?>[true, false]) {
        final bool? receivedBool = await api.echoNullableBool(sentBool);
        expect(receivedBool, sentBool);
      }
    });

    testWidgets('Null booleans serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const bool? sentBool = null;
      final bool? receivedBool = await api.echoNullableBool(sentBool);
      expect(receivedBool, sentBool);
    });

    testWidgets('Nullable strings serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      const sentString = "I'm a computer";
      final String? receivedString = await api.echoNullableString(sentString);
      expect(receivedString, sentString);
    });

    testWidgets('Null strings serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final String? receivedNullString = await api.echoNullableString(null);
      expect(receivedNullString, null);
    });

    testWidgets('Nullable Uint8List serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final data = <int>[102, 111, 114, 116, 121, 45, 116, 119, 111, 0];
      final sentUint8List = Uint8List.fromList(data);
      final Uint8List? receivedUint8List = await api.echoNullableUint8List(sentUint8List);
      expect(receivedUint8List, sentUint8List);
    });

    testWidgets('Null Uint8List serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Uint8List? receivedNullUint8List = await api.echoNullableUint8List(null);
      expect(receivedNullUint8List, null);
    });

    testWidgets('generic nullable Objects serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      const Object sentString = "I'm a computer";
      final Object? receivedString = await api.echoNullableObject(sentString);
      expect(receivedString, sentString);

      // Echo a second type as well to ensure the handling is generic.
      const Object sentInt = regularInt;
      final Object? receivedInt = await api.echoNullableObject(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('Null generic Objects serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Object? receivedNullObject = await api.echoNullableObject(null);
      expect(receivedNullObject, null);
    });

    testWidgets('nullable lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<Object?>? echoObject = await api.echoNullableList(list);
      expect(listEquals(echoObject, list), true);
    });

    testWidgets('nullable enum lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum?>? echoObject = await api.echoNullableEnumList(enumList);
      expect(listEquals(echoObject, enumList), true);
    });

    testWidgets('nullable lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes?>? echoObject = await api.echoNullableClassList(
        allNullableTypesList,
      );
      for (final (int index, AllNullableTypes? value) in echoObject!.indexed) {
        expect(value, allNullableTypesList[index]);
      }
    });

    testWidgets('nullable NonNull enum lists serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum?>? echoObject = await api.echoNullableNonNullEnumList(nonNullEnumList);
      expect(listEquals(echoObject, nonNullEnumList), true);
    });

    testWidgets('nullable NonNull lists serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes?>? echoObject = await api.echoNullableClassList(
        nonNullAllNullableTypesList,
      );
      for (final (int index, AllNullableTypes? value) in echoObject!.indexed) {
        expect(value, nonNullAllNullableTypesList[index]);
      }
    });

    testWidgets('nullable maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<Object?, Object?>? echoObject = await api.echoNullableMap(map);
      expect(mapEquals(echoObject, map), true);
    });

    testWidgets('nullable string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<String?, String?>? echoObject = await api.echoNullableStringMap(stringMap);
      expect(mapEquals(echoObject, stringMap), true);
    });

    testWidgets('nullable int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, int?>? echoObject = await api.echoNullableIntMap(intMap);
      expect(mapEquals(echoObject, intMap), true);
    });

    testWidgets('nullable enum maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum?, AnEnum?>? echoObject = await api.echoNullableEnumMap(enumMap);
      expect(mapEquals(echoObject, enumMap), true);
    });

    testWidgets('nullable class maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, AllNullableTypes?>? echoObject = await api.echoNullableClassMap(
        allNullableTypesMap,
      );
      for (final MapEntry<int?, AllNullableTypes?> entry in echoObject!.entries) {
        expect(entry.value, allNullableTypesMap[entry.key]);
      }
    });

    testWidgets('nullable NonNull string maps serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final Map<String?, String?>? echoObject = await api.echoNullableNonNullStringMap(
        nonNullStringMap,
      );
      expect(mapEquals(echoObject, nonNullStringMap), true);
    });

    testWidgets('nullable NonNull int maps serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, int?>? echoObject = await api.echoNullableNonNullIntMap(nonNullIntMap);
      expect(mapEquals(echoObject, nonNullIntMap), true);
    });

    testWidgets('nullable NonNull enum maps serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum?, AnEnum?>? echoObject = await api.echoNullableNonNullEnumMap(
        nonNullEnumMap,
      );
      expect(mapEquals(echoObject, nonNullEnumMap), true);
    });

    testWidgets('nullable NonNull class maps serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, AllNullableTypes?>? echoObject = await api.echoNullableNonNullClassMap(
        nonNullAllNullableTypesMap,
      );
      for (final MapEntry<int?, AllNullableTypes?> entry in echoObject!.entries) {
        expect(entry.value, nonNullAllNullableTypesMap[entry.key]);
      }
    });

    testWidgets('nullable enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.three;
      final AnEnum? echoEnum = await api.echoNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('nullable enums serialize and deserialize correctly (again)', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const AnotherEnum sentEnum = AnotherEnum.justInCase;
      final AnotherEnum? echoEnum = await api.echoAnotherNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('multi word nullable enums serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.fourHundredTwentyTwo;
      final AnEnum? echoEnum = await api.echoNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('null lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<Object?>? echoObject = await api.echoNullableList(null);
      expect(listEquals(echoObject, null), true);
    });

    testWidgets('null maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Map<Object?, Object?>? echoObject = await api.echoNullableMap(null);
      expect(mapEquals(echoObject, null), true);
    });

    testWidgets('null string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Map<String?, String?>? echoObject = await api.echoNullableStringMap(null);
      expect(mapEquals(echoObject, null), true);
    });

    testWidgets('null int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Map<int?, int?>? echoObject = await api.echoNullableIntMap(null);
      expect(mapEquals(echoObject, null), true);
    });

    testWidgets('null enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum? sentEnum = null;
      final AnEnum? echoEnum = await api.echoNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('null enums serialize and deserialize correctly (again)', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnotherEnum? sentEnum = null;
      final AnotherEnum? echoEnum = await api.echoAnotherNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('null classes serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final AllNullableTypes? echoObject = await api.echoAllNullableTypes(null);

      expect(echoObject, isNull);
    });

    testWidgets('optional nullable parameter', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentInt = regularInt;
      final int? receivedInt = await api.echoOptionalNullableInt(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('Null optional nullable parameter', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final int? receivedNullInt = await api.echoOptionalNullableInt();
      expect(receivedNullInt, null);
    });

    testWidgets('named nullable parameter', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      const sentString = "I'm a computer";
      final String? receivedString = await api.echoNamedNullableString(aNullableString: sentString);
      expect(receivedString, sentString);
    });

    testWidgets('Null named nullable parameter', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final String? receivedNullString = await api.echoNamedNullableString();
      expect(receivedNullString, null);
    });

    testWidgets('Signed zero equality', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(aNullableDouble: 0.0);
      final b = AllNullableTypes(aNullableDouble: -0.0);

      expect(await api.areAllNullableTypesEqual(a, b), isTrue);
    });

    testWidgets('Signed zero hashing', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(aNullableDouble: 0.0);
      final b = AllNullableTypes(aNullableDouble: -0.0);

      final int hashA = await api.getAllNullableTypesHash(a);
      final int hashB = await api.getAllNullableTypesHash(b);
      expect(hashA, hashB, reason: 'Hash codes for 0.0 and -0.0 should be equal');
    });

    testWidgets('NaN equality', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(aNullableDouble: double.nan);
      final b = AllNullableTypes(aNullableDouble: double.nan);

      expect(await api.areAllNullableTypesEqual(a, b), isTrue);
    });

    testWidgets('NaN hashing', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(aNullableDouble: double.nan);
      final b = AllNullableTypes(aNullableDouble: double.nan);

      final int hashA = await api.getAllNullableTypesHash(a);
      final int hashB = await api.getAllNullableTypesHash(b);
      expect(hashA, hashB, reason: 'Hash codes for two NaNs should be equal');
    });

    testWidgets('Collection equality with signed zero and NaN', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(
        doubleList: <double>[0.0, double.nan],
        stringMap: <String?, String?>{'k': 'v', 'n': null},
      );
      final b = AllNullableTypes(
        doubleList: <double>[-0.0, double.nan],
        stringMap: <String?, String?>{'n': null, 'k': 'v'},
      );

      expect(await api.areAllNullableTypesEqual(a, b), isTrue);
    });

    testWidgets('Collection hashing with signed zero and NaN', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(
        doubleList: <double>[0.0, double.nan],
        stringMap: <String?, String?>{'k': 'v', 'n': null},
      );
      final b = AllNullableTypes(
        doubleList: <double>[-0.0, double.nan],
        stringMap: <String?, String?>{'n': null, 'k': 'v'},
      );

      expect(await api.getAllNullableTypesHash(a), await api.getAllNullableTypesHash(b));
    });

    testWidgets('Collection hashing with null/NSNull', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(list: <Object?>[null], stringMap: <String?, String?>{'k': null});
      final b = AllNullableTypes(list: <Object?>[null], stringMap: <String?, String?>{'k': null});

      // Verify cross-platform equivalence via identical hash values.
      expect(await api.getAllNullableTypesHash(a), await api.getAllNullableTypesHash(b));
      expect(await api.areAllNullableTypesEqual(a, b), isTrue);
    });

    testWidgets('Map equality with signed zero keys and values', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(map: <Object?, Object?>{0.0: 'a', 'b': 0.0});
      final b = AllNullableTypes(map: <Object?, Object?>{-0.0: 'a', 'b': -0.0});

      expect(await api.areAllNullableTypesEqual(a, b), isTrue);
    });

    testWidgets('Map hashing with signed zero keys and values', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(map: <Object?, Object?>{0.0: 'a', 'b': 0.0});
      final b = AllNullableTypes(map: <Object?, Object?>{-0.0: 'a', 'b': -0.0});

      expect(await api.getAllNullableTypesHash(a), await api.getAllNullableTypesHash(b));
    });

    testWidgets('Map equality with null values and different keys', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(intMap: <int?, int?>{1: null});
      final b = AllNullableTypes(intMap: <int?, int?>{2: null});

      expect(await api.areAllNullableTypesEqual(a, b), isFalse);
    });

    testWidgets('Deeply nested equality', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final a = AllNullableTypes(allNullableTypes: AllNullableTypes(aNullableDouble: 0.0));
      final b = AllNullableTypes(allNullableTypes: AllNullableTypes(aNullableDouble: -0.0));

      expect(await api.areAllNullableTypesEqual(a, b), isTrue);
    });

    testWidgets('Hashing inequality across types with same values', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final a = AllNullableTypes(aNullableInt: 42);
      final b = AllNullableTypesWithoutRecursion(aNullableInt: 42);

      expect(a.hashCode, isNot(b.hashCode));

      expect(
        await api.getAllNullableTypesHash(a),
        isNot(await api.getAllNullableTypesWithoutRecursionHash(b)),
      );
    });

    const defaultValuesSupportedTargets = <TargetGenerator>[
      TargetGenerator.kotlin,
      TargetGenerator.swift,
    ];

    testWidgets('createAllTypesWithDefaults returns object with correct default values', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final AllTypesWithDefaults createdObject = await api.createAllTypesWithDefaults();

      // Verify basic field defaults
      expect(createdObject.aBool, false);
      expect(createdObject.anInt, 0);
      expect(createdObject.anInt64, 0);
      expect(createdObject.aDouble, 0.0);
      expect(createdObject.aString, '');
      expect(createdObject.anObject, 0);
      expect(createdObject.anEnum, AnEnum.one);
      expect(createdObject.anotherEnum, AnotherEnum.justInCase);

      // The collection fields should have predefined default values
      expect(createdObject.list.length, 7);
      expect(createdObject.list[0], 1);
      expect(createdObject.list[1], 'string');
      expect(createdObject.list[2], 3.0);
      expect(createdObject.list[3], true);
      expect(createdObject.list[4], AnEnum.fortyTwo);

      expect(createdObject.stringList.length, 2);
      expect(createdObject.stringList[0], 'hello');
      expect(createdObject.stringList[1], 'world');

      expect(createdObject.intList.length, 3);
      expect(createdObject.intList[0], 1);
      expect(createdObject.intList[1], 2);
      expect(createdObject.intList[2], 3);

      expect(createdObject.doubleList.length, 7);
      expect(createdObject.doubleList[0], 1.0);
      expect(createdObject.doubleList[1], 2.0);
      expect(createdObject.doubleList[2], 3.0);
      expect(createdObject.doubleList[3], 5.0);
      expect(createdObject.doubleList[4], 10.0);
      expect(createdObject.doubleList[5], 20.0);
      expect(createdObject.doubleList[6], 3.0);

      expect(createdObject.boolList.length, 3);
      expect(createdObject.boolList[0], true);
      expect(createdObject.boolList[1], false);
      expect(createdObject.boolList[2], true);

      expect(createdObject.enumList.length, 5);
      expect(createdObject.enumList[0], AnEnum.one);
      expect(createdObject.enumList[1], AnEnum.two);
      expect(createdObject.enumList[2], AnEnum.three);
      expect(createdObject.enumList[3], AnEnum.fortyTwo);
      expect(createdObject.enumList[4], AnEnum.fourHundredTwentyTwo);

      expect(createdObject.objectList.length, 7);
      expect(createdObject.objectList[0], 1);
      expect(createdObject.objectList[1], 'string');
      expect(createdObject.objectList[2], 3.0);
      expect(createdObject.objectList[3], true);
      expect(createdObject.objectList[4], AnEnum.fortyTwo);

      expect(createdObject.listList.length, 8);
      expect(createdObject.mapList.length, 7);
      expect(createdObject.map.length, 7);
      expect(createdObject.stringMap.length, 3);
      expect(createdObject.intMap.length, 3);
      expect(createdObject.enumMap.length, 3);
      expect(createdObject.objectMap.length, 7);
      expect(createdObject.listMap.length, 7);
      expect(createdObject.mapMap.length, 7);

      // Verify some key map contents
      expect(createdObject.stringMap['hello'], 'world');
      expect(createdObject.stringMap['lorem'], 'ipsum');
      expect(createdObject.stringMap['golub'], 'rocks');

      expect(createdObject.intMap[1], 2);
      expect(createdObject.intMap[3], 4);
      expect(createdObject.intMap[5], 6);

      expect(createdObject.enumMap[AnEnum.one], AnEnum.two);
      expect(createdObject.enumMap[AnEnum.three], AnEnum.fortyTwo);
      expect(createdObject.enumMap[AnEnum.fourHundredTwentyTwo], AnEnum.one);

      // Verify objectMap contains the expected keys
      expect(createdObject.objectMap[1], 'hello');
      expect(createdObject.objectMap['world'], 2.0);
      expect(createdObject.objectMap[AnEnum.one], 'hello');
      expect(createdObject.objectMap['worldEnum'], AnEnum.two);

      // But the nested ImmutableAllTypes should have predefined values
      final ImmutableAllTypes immutable = createdObject.allTypes;

      // Verify immutable basic fields
      expect(immutable.aBool, false);
      expect(immutable.anInt, 0);
      expect(immutable.anInt64, 0);
      expect(immutable.aDouble, 0);
      expect(immutable.anEnum, AnEnum.one);
      expect(immutable.anotherEnum, AnotherEnum.justInCase);
      expect(immutable.aString, 'some string');
      expect(immutable.anObject, 0);

      // Verify predefined list values
      expect(immutable.list.length, 7);
      expect(immutable.list[0], 1);
      expect(immutable.list[1], 'string');
      expect(immutable.list[2], 3.0);
      expect(immutable.list[3], true);
      expect(immutable.list[4], AnEnum.fortyTwo);
      expect(immutable.list[5], isA<List<Object?>>());
      expect(immutable.list[6], <String, String>{'hello': 'world'});

      expect(immutable.stringList.length, 2);
      expect(immutable.stringList[0], 'hello');
      expect(immutable.stringList[1], 'world');

      expect(immutable.intList.length, 3);
      expect(immutable.intList[0], 1);
      expect(immutable.intList[1], 2);
      expect(immutable.intList[2], 3);

      expect(immutable.doubleList.length, 7);
      expect(immutable.doubleList[0], 1.0);
      expect(immutable.doubleList[1], 2.0);
      expect(immutable.doubleList[2], 3.0);
      expect(immutable.doubleList[3], 5);
      expect(immutable.doubleList[4], 10);
      expect(immutable.doubleList[5], 20.0);
      expect(immutable.doubleList[6], 3);

      expect(immutable.boolList.length, 3);
      expect(immutable.boolList[0], true);
      expect(immutable.boolList[1], false);
      expect(immutable.boolList[2], true);

      expect(immutable.enumList.length, 5);
      expect(immutable.enumList[0], AnEnum.one);
      expect(immutable.enumList[1], AnEnum.two);
      expect(immutable.enumList[2], AnEnum.three);
      expect(immutable.enumList[3], AnEnum.fortyTwo);
      expect(immutable.enumList[4], AnEnum.fourHundredTwentyTwo);

      expect(immutable.objectList.length, 7);
      expect(immutable.objectList[0], 1);
      expect(immutable.objectList[1], 'string');
      expect(immutable.objectList[2], 3.0);
      expect(immutable.objectList[3], true);
      expect(immutable.objectList[4], AnEnum.fortyTwo);
      expect(immutable.objectList[5], isA<List<Object?>>());
      expect(immutable.objectList[6], <String, String>{'hello': 'world'});

      // Verify predefined map values
      expect(immutable.stringMap.length, 3);
      expect(immutable.stringMap['hello'], 'world');
      expect(immutable.stringMap['lorem'], 'ipsum');
      expect(immutable.stringMap['golub'], 'rocks');

      expect(immutable.intMap.length, 3);
      expect(immutable.intMap[1], 2);
      expect(immutable.intMap[3], 4);
      expect(immutable.intMap[5], 6);

      expect(immutable.enumMap.length, 3);
      expect(immutable.enumMap[AnEnum.one], AnEnum.two);
      expect(immutable.enumMap[AnEnum.three], AnEnum.fortyTwo);
      expect(immutable.enumMap[AnEnum.fourHundredTwentyTwo], AnEnum.one);

      expect(immutable.objectMap.length, 7);
      expect(immutable.objectMap[1], 'hello');
      expect(immutable.objectMap['world'], 2.0);
      expect(immutable.objectMap[AnEnum.one], 'hello');
      expect(immutable.objectMap['worldEnum'], AnEnum.two);
      expect(immutable.objectMap['list'], <int>[1, 2, 3]);
      expect(immutable.objectMap['map'], <String, String>{'hello': 'world'});
      expect(immutable.objectMap['doubleMap'], <int, num>{1: 1, 2: 0, 3: 3.0});

      expect(immutable.listMap.length, 7);
      expect(immutable.listMap[1], <int>[1, 2, 3]);
      expect(immutable.listMap[2], <String>['hello', 'world']);
      expect(immutable.listMap[3], <bool>[true, false, true]);
      expect(immutable.listMap[4], <AnEnum>[AnEnum.one, AnEnum.two, AnEnum.three]);
      expect(immutable.listMap[5], <List<Object?>>[
        <Object?>[],
        <Object?>[1, 2, 3],
      ]);
      expect(immutable.listMap[6], <Map<String, String>>[
        <String, String>{'hello': 'world'},
        <String, String>{'lorem': 'ipsum'},
      ]);
      expect(immutable.listMap[7], <num>[2, 3.0, 5, 10, 20.0, 3]);

      expect(immutable.mapMap.length, 7);
      expect(immutable.mapMap[1], <int, String>{1: 'hello', 2: 'world'});
      expect(immutable.mapMap[2], <String, int>{'hello': 1, 'world': 2});
      expect(immutable.mapMap[3], <AnEnum, String>{AnEnum.one: 'hello', AnEnum.two: 'world'});
      expect(immutable.mapMap[4], <String, AnEnum>{'hello': AnEnum.one, 'world': AnEnum.two});
      expect(immutable.mapMap[5], <int, List<Object>>{
        1: <int>[1, 2, 3],
        2: <String>['hello', 'world'],
      });
      expect(immutable.mapMap[6], <String, Map<String, String>>{
        'hello': <String, String>{'hello': 'world'},
        'lorem': <String, String>{'lorem': 'ipsum'},
      });
      expect(immutable.mapMap[7], <AnEnum, Map<String, num>>{
        AnEnum.one: <String, num>{'hello': 0.0, 'world': 1},
      });
    }, skip: !defaultValuesSupportedTargets.contains(targetGenerator));

    testWidgets('echoAllTypesWithDefaults preserves default values across platforms', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      // Test that our test data with defaults roundtrips correctly
      final AllTypesWithDefaults echoedObject = await api.echoAllTypesWithDefaults(
        allTypesWithDefaults,
      );
      expect(echoedObject, allTypesWithDefaults);
    }, skip: !defaultValuesSupportedTargets.contains(targetGenerator));

    testWidgets('default values are correctly generated in target platform', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      // Create object with defaults on the platform side
      final AllTypesWithDefaults platformDefaults = await api.createAllTypesWithDefaults();

      // Echo it back to ensure serialization works
      final AllTypesWithDefaults echoedDefaults = await api.echoAllTypesWithDefaults(
        platformDefaults,
      );

      // Should be equal to themselves
      expect(echoedDefaults, platformDefaults);

      // Should match our local defaults
      expect(platformDefaults.aBool, allTypesWithDefaults.aBool);
      expect(platformDefaults.anInt, allTypesWithDefaults.anInt);
      expect(platformDefaults.anInt64, allTypesWithDefaults.anInt64);
      expect(platformDefaults.aDouble, allTypesWithDefaults.aDouble);
      expect(platformDefaults.aString, allTypesWithDefaults.aString);
      expect(platformDefaults.anObject, allTypesWithDefaults.anObject);
      expect(platformDefaults.anEnum, allTypesWithDefaults.anEnum);
      expect(platformDefaults.anotherEnum, allTypesWithDefaults.anotherEnum);

      // Verify the nested ImmutableAllTypes matches
      expect(platformDefaults.allTypes.aBool, allTypesWithDefaults.allTypes.aBool);
      expect(platformDefaults.allTypes.aString, allTypesWithDefaults.allTypes.aString);
      expect(
        platformDefaults.allTypes.stringList.length,
        allTypesWithDefaults.allTypes.stringList.length,
      );
      expect(
        platformDefaults.allTypes.stringMap.length,
        allTypesWithDefaults.allTypes.stringMap.length,
      );
    }, skip: !defaultValuesSupportedTargets.contains(targetGenerator));
  });

  group('Host async API tests', () {
    testWidgets('basic void->void call works', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(api.noopAsync(), completes);
    });

    testWidgets('async errors are returned from non void methods correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      expect(() async {
        await api.throwAsyncError();
      }, throwsA(isA<PlatformException>()));
    });

    testWidgets('async errors are returned from void methods correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(() async {
        await api.throwAsyncErrorFromVoid();
      }, throwsA(isA<PlatformException>()));
    });

    testWidgets('async flutter errors are returned from non void methods correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      expect(
        () => api.throwAsyncFlutterError(),
        throwsA(
          (dynamic e) =>
              e is PlatformException &&
              e.code == 'code' &&
              e.message == 'message' &&
              e.details == 'details',
        ),
      );
    });

    testWidgets('all datatypes async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final AllTypes echoObject = await api.echoAsyncAllTypes(genericAllTypes);

      expect(echoObject, genericAllTypes);
    });

    testWidgets('all nullable async datatypes serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final AllNullableTypes? echoObject = await api.echoAsyncNullableAllNullableTypes(
        recursiveAllNullableTypes,
      );

      expect(echoObject, recursiveAllNullableTypes);
    });

    testWidgets('all null datatypes async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final allTypesNull = AllNullableTypes();

      final AllNullableTypes? echoNullFilledClass = await api.echoAsyncNullableAllNullableTypes(
        allTypesNull,
      );
      expect(echoNullFilledClass, allTypesNull);
    });

    testWidgets(
      'all nullable async datatypes without recursion serialize and deserialize correctly',
      (WidgetTester _) async {
        final api = HostIntegrationCoreApi();

        final AllNullableTypesWithoutRecursion? echoObject = await api
            .echoAsyncNullableAllNullableTypesWithoutRecursion(
              genericAllNullableTypesWithoutRecursion,
            );

        expect(echoObject, genericAllNullableTypesWithoutRecursion);
      },
    );

    testWidgets('all null datatypes without recursion async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final allTypesNull = AllNullableTypesWithoutRecursion();

      final AllNullableTypesWithoutRecursion? echoNullFilledClass = await api
          .echoAsyncNullableAllNullableTypesWithoutRecursion(allTypesNull);
      expect(echoNullFilledClass, allTypesNull);
    });

    testWidgets('Int async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentInt = regularInt;
      final int receivedInt = await api.echoAsyncInt(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('Int64 async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentInt = biggerThanBigInt;
      final int receivedInt = await api.echoAsyncInt(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('Doubles async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentDouble = 2.0694;
      final double receivedDouble = await api.echoAsyncDouble(sentDouble);
      expect(receivedDouble, sentDouble);
    });

    testWidgets('booleans async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      for (final sentBool in <bool>[true, false]) {
        final bool receivedBool = await api.echoAsyncBool(sentBool);
        expect(receivedBool, sentBool);
      }
    });

    testWidgets('strings async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentObject = 'Hello, asynchronously!';

      final String echoObject = await api.echoAsyncString(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('Uint8List async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final data = <int>[102, 111, 114, 116, 121, 45, 116, 119, 111, 0];
      final sentUint8List = Uint8List.fromList(data);
      final Uint8List receivedUint8List = await api.echoAsyncUint8List(sentUint8List);
      expect(receivedUint8List, sentUint8List);
    });

    testWidgets('generic Objects async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      const Object sentString = "I'm a computer";
      final Object receivedString = await api.echoAsyncObject(sentString);
      expect(receivedString, sentString);

      // Echo a second type as well to ensure the handling is generic.
      const Object sentInt = regularInt;
      final Object receivedInt = await api.echoAsyncObject(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<Object?> echoObject = await api.echoAsyncList(list);
      expect(listEquals(echoObject, list), true);
    });

    testWidgets('enum lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum?> echoObject = await api.echoAsyncEnumList(enumList);
      expect(listEquals(echoObject, enumList), true);
    });

    testWidgets('class lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes?> echoObject = await api.echoAsyncClassList(allNullableTypesList);
      for (final (int index, AllNullableTypes? value) in echoObject.indexed) {
        expect(value, allNullableTypesList[index]);
      }
    });

    testWidgets('maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<Object?, Object?> echoObject = await api.echoAsyncMap(map);
      expect(mapEquals(echoObject, map), true);
    });

    testWidgets('string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<String?, String?> echoObject = await api.echoAsyncStringMap(stringMap);
      expect(mapEquals(echoObject, stringMap), true);
    });

    testWidgets('int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, int?> echoObject = await api.echoAsyncIntMap(intMap);
      expect(mapEquals(echoObject, intMap), true);
    });

    testWidgets('enum maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum?, AnEnum?> echoObject = await api.echoAsyncEnumMap(enumMap);
      expect(mapEquals(echoObject, enumMap), true);
    });

    testWidgets('class maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, AllNullableTypes?> echoObject = await api.echoAsyncClassMap(
        allNullableTypesMap,
      );
      for (final MapEntry<int?, AllNullableTypes?> entry in echoObject.entries) {
        expect(entry.value, allNullableTypesMap[entry.key]);
      }
    });

    testWidgets('enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.three;
      final AnEnum echoEnum = await api.echoAsyncEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('enums serialize and deserialize correctly (again)', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnotherEnum sentEnum = AnotherEnum.justInCase;
      final AnotherEnum echoEnum = await api.echoAnotherAsyncEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('multi word enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.fourHundredTwentyTwo;
      final AnEnum echoEnum = await api.echoAsyncEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('nullable Int async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentInt = regularInt;
      final int? receivedInt = await api.echoAsyncNullableInt(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('nullable Int64 async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentInt = biggerThanBigInt;
      final int? receivedInt = await api.echoAsyncNullableInt(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('nullable Doubles async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const sentDouble = 2.0694;
      final double? receivedDouble = await api.echoAsyncNullableDouble(sentDouble);
      expect(receivedDouble, sentDouble);
    });

    testWidgets('nullable booleans async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      for (final sentBool in <bool>[true, false]) {
        final bool? receivedBool = await api.echoAsyncNullableBool(sentBool);
        expect(receivedBool, sentBool);
      }
    });

    testWidgets('nullable strings async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const sentObject = 'Hello, asynchronously!';

      final String? echoObject = await api.echoAsyncNullableString(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('nullable Uint8List async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final data = <int>[102, 111, 114, 116, 121, 45, 116, 119, 111, 0];
      final sentUint8List = Uint8List.fromList(data);
      final Uint8List? receivedUint8List = await api.echoAsyncNullableUint8List(sentUint8List);
      expect(receivedUint8List, sentUint8List);
    });

    testWidgets('nullable generic Objects async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      const Object sentString = "I'm a computer";
      final Object? receivedString = await api.echoAsyncNullableObject(sentString);
      expect(receivedString, sentString);

      // Echo a second type as well to ensure the handling is generic.
      const Object sentInt = regularInt;
      final Object? receivedInt = await api.echoAsyncNullableObject(sentInt);
      expect(receivedInt, sentInt);
    });

    testWidgets('nullable lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<Object?>? echoObject = await api.echoAsyncNullableList(list);
      expect(listEquals(echoObject, list), true);
    });

    testWidgets('nullable enum lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum?>? echoObject = await api.echoAsyncNullableEnumList(enumList);
      expect(listEquals(echoObject, enumList), true);
    });

    testWidgets('nullable class lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes?>? echoObject = await api.echoAsyncNullableClassList(
        allNullableTypesList,
      );
      for (final (int index, AllNullableTypes? value) in echoObject!.indexed) {
        expect(value, allNullableTypesList[index]);
      }
    });

    testWidgets('nullable maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<Object?, Object?>? echoObject = await api.echoAsyncNullableMap(map);
      expect(mapEquals(echoObject, map), true);
    });

    testWidgets('nullable string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<String?, String?>? echoObject = await api.echoAsyncNullableStringMap(stringMap);
      expect(mapEquals(echoObject, stringMap), true);
    });

    testWidgets('nullable int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, int?>? echoObject = await api.echoAsyncNullableIntMap(intMap);
      expect(mapEquals(echoObject, intMap), true);
    });

    testWidgets('nullable enum maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum?, AnEnum?>? echoObject = await api.echoAsyncNullableEnumMap(enumMap);
      expect(mapEquals(echoObject, enumMap), true);
    });

    testWidgets('nullable class maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, AllNullableTypes?>? echoObject = await api.echoAsyncNullableClassMap(
        allNullableTypesMap,
      );
      for (final MapEntry<int?, AllNullableTypes?> entry in echoObject!.entries) {
        expect(entry.value, allNullableTypesMap[entry.key]);
      }
    });

    testWidgets('nullable enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.three;
      final AnEnum? echoEnum = await api.echoAsyncNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('nullable enums serialize and deserialize correctly (again)', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const AnotherEnum sentEnum = AnotherEnum.justInCase;
      final AnotherEnum? echoEnum = await api.echoAnotherAsyncNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('nullable enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.fortyTwo;
      final AnEnum? echoEnum = await api.echoAsyncNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('null Ints async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final int? receivedInt = await api.echoAsyncNullableInt(null);
      expect(receivedInt, null);
    });

    testWidgets('null Doubles async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final double? receivedDouble = await api.echoAsyncNullableDouble(null);
      expect(receivedDouble, null);
    });

    testWidgets('null booleans async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final bool? receivedBool = await api.echoAsyncNullableBool(null);
      expect(receivedBool, null);
    });

    testWidgets('null strings async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final String? echoObject = await api.echoAsyncNullableString(null);
      expect(echoObject, null);
    });

    testWidgets('null Uint8List async serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Uint8List? receivedUint8List = await api.echoAsyncNullableUint8List(null);
      expect(receivedUint8List, null);
    });

    testWidgets('null generic Objects async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final Object? receivedString = await api.echoAsyncNullableObject(null);
      expect(receivedString, null);
    });

    testWidgets('null lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<Object?>? echoObject = await api.echoAsyncNullableList(null);
      expect(listEquals(echoObject, null), true);
    });

    testWidgets('null maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Map<Object?, Object?>? echoObject = await api.echoAsyncNullableMap(null);
      expect(mapEquals(echoObject, null), true);
    });

    testWidgets('null string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Map<String?, String?>? echoObject = await api.echoAsyncNullableStringMap(null);
      expect(mapEquals(echoObject, null), true);
    });

    testWidgets('null int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Map<int?, int?>? echoObject = await api.echoAsyncNullableIntMap(null);
      expect(mapEquals(echoObject, null), true);
    });

    testWidgets('null enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum? sentEnum = null;
      final AnEnum? echoEnum = await api.echoAsyncNullableEnum(null);
      expect(echoEnum, sentEnum);
    });

    testWidgets('null enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnotherEnum? sentEnum = null;
      final AnotherEnum? echoEnum = await api.echoAnotherAsyncNullableEnum(null);
      expect(echoEnum, sentEnum);
    });

    const modernAsyncSupportedTargets = <TargetGenerator>[
      TargetGenerator.kotlin,
      TargetGenerator.swift,
    ];

    testWidgets(
      'all nullable async datatypes serialize and deserialize correctly using `await`-style',
      (WidgetTester _) async {
        final api = HostIntegrationCoreApi();

        final AllNullableTypes? echoObject = await api.echoModernAsyncNullableAllNullableTypes(
          recursiveAllNullableTypes,
        );

        expect(echoObject, recursiveAllNullableTypes);
      },
      skip: !modernAsyncSupportedTargets.contains(targetGenerator),
    );

    testWidgets('all datatypes async serialize and deserialize correctly using `await`-style', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final AllTypes echoObject = await api.echoModernAsyncAllTypes(genericAllTypes);

      expect(echoObject, genericAllTypes);
    }, skip: !modernAsyncSupportedTargets.contains(targetGenerator));

    testWidgets(
      'all datatypes async serialize and deserialize correctly using `await`-style and does not throw',
      (WidgetTester _) async {
        final api = HostIntegrationCoreApi();

        final AllTypes echoObject = await api.echoModernAsyncAllTypesAndNotThrow(genericAllTypes);

        expect(echoObject, genericAllTypes);
      },
      skip: !modernAsyncSupportedTargets.contains(targetGenerator),
    );

    testWidgets('all datatypes async serialize correctly using `await`-style and throws', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      await expectLater(
        () => api.echoModernAsyncAllTypesAndThrow(genericAllTypes),
        throwsA(isA<PlatformException>()),
      );
    }, skip: !modernAsyncSupportedTargets.contains(targetGenerator));

    testWidgets('all null datatypes async serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final allTypesNull = AllNullableTypes();

      final AllNullableTypes? echoNullFilledClass = await api.echoAsyncNullableAllNullableTypes(
        allTypesNull,
      );
      expect(echoNullFilledClass, allTypesNull);
    });

    testWidgets(
      'all null datatypes async serialize and deserialize correctly using `await`-style',
      (WidgetTester _) async {
        final api = HostIntegrationCoreApi();

        final allTypesNull = AllNullableTypes();

        final AllNullableTypes? echoNullFilledClass = await api
            .echoModernAsyncNullableAllNullableTypes(allTypesNull);
        expect(echoNullFilledClass, allTypesNull);
      },
      skip: !modernAsyncSupportedTargets.contains(targetGenerator),
    );
  });

  group('Host API with suffix', () {
    testWidgets('echo string succeeds with suffix with multiple instances', (_) async {
      final apiWithSuffixOne = HostSmallApi(messageChannelSuffix: 'suffixOne');
      final apiWithSuffixTwo = HostSmallApi(messageChannelSuffix: 'suffixTwo');
      const sentString = "I'm a computer";
      final String echoStringOne = await apiWithSuffixOne.echo(sentString);
      final String echoStringTwo = await apiWithSuffixTwo.echo(sentString);
      expect(sentString, echoStringOne);
      expect(sentString, echoStringTwo);
    });

    testWidgets('multiple instances will have different platform channel names', (_) async {
      // The only way to get the channel name back is to throw an exception.
      // These APIs have no corresponding APIs on the host platforms.
      final apiWithSuffixOne = HostSmallApi(messageChannelSuffix: 'suffixWithNoHost');
      final apiWithSuffixTwo = HostSmallApi(messageChannelSuffix: 'suffixWithoutHost');
      const sentString = "I'm a computer";
      try {
        await apiWithSuffixOne.echo(sentString);
      } on PlatformException catch (e) {
        expect(e.message, contains('suffixWithNoHost'));
      }
      try {
        await apiWithSuffixTwo.echo(sentString);
      } on PlatformException catch (e) {
        expect(e.message, contains('suffixWithoutHost'));
      }
    });
  });

  // These tests rely on the async Dart->host calls to work correctly, since
  // the host->Dart call is wrapped in a driving Dart->host call, so any test
  // added to this group should have coverage of the relevant arguments and
  // return value in the "Host async API tests" group.
  group('Flutter API tests', () {
    setUp(() {
      FlutterIntegrationCoreApi.setUp(FlutterApiTestImplementation());
      FlutterCallbackCoreApi.setUp(_FlutterCallbackApiTestImplementation());
    });

    testWidgets('basic void->void call works', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(api.callFlutterNoop(), completes);
    });

    testWidgets('async FlutterApi works on proper thread and isolate', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(await api.callFlutterIsAsyncFlutterApiOnRoot(), isTrue);
    });

    testWidgets('callback basic void->void call works', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(api.callFlutterCallbackNoop(), completes);
    });

    testWidgets('callback echoString works', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final String echo = await api.callFlutterCallbackEchoString('hello');
      expect(echo, 'hello');
    });

    testWidgets('errors are returned from non void methods correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(() async {
        await api.callFlutterThrowError();
      }, throwsA(isA<PlatformException>()));
    });

    testWidgets('callback errors are returned from non void methods correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      expect(() async {
        await api.callFlutterCallbackThrowError();
      }, throwsA(isA<PlatformException>()));
    });

    testWidgets('errors are returned from void methods correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(() async {
        await api.callFlutterThrowErrorFromVoid();
      }, throwsA(isA<PlatformException>()));
    });

    testWidgets('callback errors are returned from void methods correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      expect(() async {
        await api.callFlutterCallbackThrowErrorFromVoid();
      }, throwsA(isA<PlatformException>()));
    });

    testWidgets('all datatypes serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final AllTypes echoObject = await api.callFlutterEchoAllTypes(genericAllTypes);

      expect(echoObject, genericAllTypes);
    });

    testWidgets('Arguments of multiple types serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      const aNullableString = 'this is a String';
      const aNullableBool = false;
      const int aNullableInt = regularInt;

      final AllNullableTypes compositeObject = await api.callFlutterSendMultipleNullableTypes(
        aNullableBool,
        aNullableInt,
        aNullableString,
      );
      expect(compositeObject.aNullableInt, aNullableInt);
      expect(compositeObject.aNullableBool, aNullableBool);
      expect(compositeObject.aNullableString, aNullableString);
    });

    testWidgets('Arguments of multiple null types serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final AllNullableTypes compositeObject = await api.callFlutterSendMultipleNullableTypes(
        null,
        null,
        null,
      );
      expect(compositeObject.aNullableInt, null);
      expect(compositeObject.aNullableBool, null);
      expect(compositeObject.aNullableString, null);
    });

    testWidgets(
      'Arguments of multiple types serialize and deserialize correctly (WithoutRecursion)',
      (WidgetTester _) async {
        final api = HostIntegrationCoreApi();
        const aNullableString = 'this is a String';
        const aNullableBool = false;
        const int aNullableInt = regularInt;

        final AllNullableTypesWithoutRecursion compositeObject = await api
            .callFlutterSendMultipleNullableTypesWithoutRecursion(
              aNullableBool,
              aNullableInt,
              aNullableString,
            );
        expect(compositeObject.aNullableInt, aNullableInt);
        expect(compositeObject.aNullableBool, aNullableBool);
        expect(compositeObject.aNullableString, aNullableString);
      },
    );

    testWidgets(
      'Arguments of multiple null types serialize and deserialize correctly (WithoutRecursion)',
      (WidgetTester _) async {
        final api = HostIntegrationCoreApi();

        final AllNullableTypesWithoutRecursion compositeObject = await api
            .callFlutterSendMultipleNullableTypesWithoutRecursion(null, null, null);
        expect(compositeObject.aNullableInt, null);
        expect(compositeObject.aNullableBool, null);
        expect(compositeObject.aNullableString, null);
      },
    );

    testWidgets('booleans serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      for (final sentObject in <bool>[true, false]) {
        final bool echoObject = await api.callFlutterEchoBool(sentObject);
        expect(echoObject, sentObject);
      }
    });

    testWidgets('ints serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentObject = regularInt;
      final int echoObject = await api.callFlutterEchoInt(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('doubles serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentObject = 2.0694;
      final double echoObject = await api.callFlutterEchoDouble(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('strings serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentObject = 'Hello Dart!';
      final String echoObject = await api.callFlutterEchoString(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('Uint8Lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final data = <int>[102, 111, 114, 116, 121, 45, 116, 119, 111, 0];
      final sentObject = Uint8List.fromList(data);
      final Uint8List echoObject = await api.callFlutterEchoUint8List(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<Object?> echoObject = await api.callFlutterEchoList(list);
      expect(listEquals(echoObject, list), true);
    });

    testWidgets('enum lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum?> echoObject = await api.callFlutterEchoEnumList(enumList);
      expect(listEquals(echoObject, enumList), true);
    });

    testWidgets('class lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes?> echoObject = await api.callFlutterEchoClassList(
        allNullableTypesList,
      );
      for (final (int index, AllNullableTypes? value) in echoObject.indexed) {
        expect(value, allNullableTypesList[index]);
      }
    });

    testWidgets('NonNull enum lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum> echoObject = await api.callFlutterEchoNonNullEnumList(nonNullEnumList);
      expect(listEquals(echoObject, nonNullEnumList), true);
    });

    testWidgets('NonNull class lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes> echoObject = await api.callFlutterEchoNonNullClassList(
        nonNullAllNullableTypesList,
      );
      for (final (int index, AllNullableTypes? value) in echoObject.indexed) {
        expect(value, nonNullAllNullableTypesList[index]);
      }
    });

    testWidgets('maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<Object?, Object?> echoObject = await api.callFlutterEchoMap(map);
      expect(mapEquals(echoObject, map), true);
    });

    testWidgets('string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<String?, String?> echoObject = await api.callFlutterEchoStringMap(stringMap);
      expect(mapEquals(echoObject, stringMap), true);
    });

    testWidgets('int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, int?> echoObject = await api.callFlutterEchoIntMap(intMap);
      expect(mapEquals(echoObject, intMap), true);
    });

    testWidgets('enum maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum?, AnEnum?> echoObject = await api.callFlutterEchoEnumMap(enumMap);
      expect(mapEquals(echoObject, enumMap), true);
    });

    testWidgets('class maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, AllNullableTypes?> echoObject = await api.callFlutterEchoClassMap(
        allNullableTypesMap,
      );
      for (final MapEntry<int?, AllNullableTypes?> entry in echoObject.entries) {
        expect(entry.value, allNullableTypesMap[entry.key]);
      }
    });

    testWidgets('NonNull string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<String, String> echoObject = await api.callFlutterEchoNonNullStringMap(
        nonNullStringMap,
      );
      expect(mapEquals(echoObject, nonNullStringMap), true);
    });

    testWidgets('NonNull int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int, int> echoObject = await api.callFlutterEchoNonNullIntMap(nonNullIntMap);
      expect(mapEquals(echoObject, nonNullIntMap), true);
    });

    testWidgets('NonNull enum maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum, AnEnum> echoObject = await api.callFlutterEchoNonNullEnumMap(
        nonNullEnumMap,
      );
      expect(mapEquals(echoObject, nonNullEnumMap), true);
    });

    testWidgets('NonNull class maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int, AllNullableTypes> echoObject = await api.callFlutterEchoNonNullClassMap(
        nonNullAllNullableTypesMap,
      );
      for (final MapEntry<int, AllNullableTypes> entry in echoObject.entries) {
        expect(entry.value, nonNullAllNullableTypesMap[entry.key]);
      }
    });

    testWidgets('enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.three;
      final AnEnum echoEnum = await api.callFlutterEchoEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('enums serialize and deserialize correctly (again)', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnotherEnum sentEnum = AnotherEnum.justInCase;
      final AnotherEnum echoEnum = await api.callFlutterEchoAnotherEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('multi word enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.fortyTwo;
      final AnEnum echoEnum = await api.callFlutterEchoEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('nullable booleans serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      for (final sentObject in <bool?>[true, false]) {
        final bool? echoObject = await api.callFlutterEchoNullableBool(sentObject);
        expect(echoObject, sentObject);
      }
    });

    testWidgets('null booleans serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const bool? sentObject = null;
      final bool? echoObject = await api.callFlutterEchoNullableBool(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('nullable ints serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentObject = regularInt;
      final int? echoObject = await api.callFlutterEchoNullableInt(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('nullable big ints serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const int sentObject = biggerThanBigInt;
      final int? echoObject = await api.callFlutterEchoNullableInt(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('null ints serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final int? echoObject = await api.callFlutterEchoNullableInt(null);
      expect(echoObject, null);
    });

    testWidgets('nullable doubles serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentObject = 2.0694;
      final double? echoObject = await api.callFlutterEchoNullableDouble(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('null doubles serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final double? echoObject = await api.callFlutterEchoNullableDouble(null);
      expect(echoObject, null);
    });

    testWidgets('nullable strings serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const sentObject = "I'm a computer";
      final String? echoObject = await api.callFlutterEchoNullableString(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('null strings serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final String? echoObject = await api.callFlutterEchoNullableString(null);
      expect(echoObject, null);
    });

    testWidgets('nullable Uint8Lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final data = <int>[102, 111, 114, 116, 121, 45, 116, 119, 111, 0];
      final sentObject = Uint8List.fromList(data);
      final Uint8List? echoObject = await api.callFlutterEchoNullableUint8List(sentObject);
      expect(echoObject, sentObject);
    });

    testWidgets('null Uint8Lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Uint8List? echoObject = await api.callFlutterEchoNullableUint8List(null);
      expect(echoObject, null);
    });

    testWidgets('nullable lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<Object?>? echoObject = await api.callFlutterEchoNullableList(list);
      expect(listEquals(echoObject, list), true);
    });

    testWidgets('nullable enum lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum?>? echoObject = await api.callFlutterEchoNullableEnumList(enumList);
      expect(listEquals(echoObject, enumList), true);
    });

    testWidgets('nullable class lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes?>? echoObject = await api.callFlutterEchoNullableClassList(
        allNullableTypesList,
      );
      for (final (int index, AllNullableTypes? value) in echoObject!.indexed) {
        expect(value, allNullableTypesList[index]);
      }
    });

    testWidgets('nullable NonNull enum lists serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final List<AnEnum?>? echoObject = await api.callFlutterEchoNullableNonNullEnumList(
        nonNullEnumList,
      );
      expect(listEquals(echoObject, nonNullEnumList), true);
    });

    testWidgets('nullable NonNull class lists serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      final List<AllNullableTypes?>? echoObject = await api.callFlutterEchoNullableNonNullClassList(
        nonNullAllNullableTypesList,
      );
      for (final (int index, AllNullableTypes? value) in echoObject!.indexed) {
        expect(value, nonNullAllNullableTypesList[index]);
      }
    });

    testWidgets('null lists serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final List<Object?>? echoObject = await api.callFlutterEchoNullableList(null);
      expect(listEquals(echoObject, null), true);
    });

    testWidgets('nullable maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<Object?, Object?>? echoObject = await api.callFlutterEchoNullableMap(map);
      expect(mapEquals(echoObject, map), true);
    });

    testWidgets('null maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Map<Object?, Object?>? echoObject = await api.callFlutterEchoNullableMap(null);
      expect(mapEquals(echoObject, null), true);
    });

    testWidgets('nullable string maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<String?, String?>? echoObject = await api.callFlutterEchoNullableStringMap(
        stringMap,
      );
      expect(mapEquals(echoObject, stringMap), true);
    });

    testWidgets('nullable int maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, int?>? echoObject = await api.callFlutterEchoNullableIntMap(intMap);
      expect(mapEquals(echoObject, intMap), true);
    });

    testWidgets('nullable enum maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum?, AnEnum?>? echoObject = await api.callFlutterEchoNullableEnumMap(enumMap);
      expect(mapEquals(echoObject, enumMap), true);
    });

    testWidgets('nullable class maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, AllNullableTypes?>? echoObject = await api.callFlutterEchoNullableClassMap(
        allNullableTypesMap,
      );
      for (final MapEntry<int?, AllNullableTypes?> entry in echoObject!.entries) {
        expect(entry.value, allNullableTypesMap[entry.key]);
      }
    });

    testWidgets('nullable NonNull string maps serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final Map<String?, String?>? echoObject = await api.callFlutterEchoNullableNonNullStringMap(
        nonNullStringMap,
      );
      expect(mapEquals(echoObject, nonNullStringMap), true);
    });

    testWidgets('nullable NonNull int maps serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, int?>? echoObject = await api.callFlutterEchoNullableNonNullIntMap(
        nonNullIntMap,
      );
      expect(mapEquals(echoObject, nonNullIntMap), true);
    });

    testWidgets('nullable NonNull enum maps serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final Map<AnEnum?, AnEnum?>? echoObject = await api.callFlutterEchoNullableNonNullEnumMap(
        nonNullEnumMap,
      );
      expect(mapEquals(echoObject, nonNullEnumMap), true);
    });

    testWidgets('nullable NonNull class maps serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();
      final Map<int?, AllNullableTypes?>? echoObject = await api
          .callFlutterEchoNullableNonNullClassMap(nonNullAllNullableTypesMap);
      for (final MapEntry<int?, AllNullableTypes?> entry in echoObject!.entries) {
        expect(entry.value, nonNullAllNullableTypesMap[entry.key]);
      }
    });

    testWidgets('null maps serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      final Map<int?, int?>? echoObject = await api.callFlutterEchoNullableIntMap(null);
      expect(mapEquals(echoObject, null), true);
    });

    testWidgets('nullable enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.three;
      final AnEnum? echoEnum = await api.callFlutterEchoNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('nullable enums serialize and deserialize correctly (again)', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const AnotherEnum sentEnum = AnotherEnum.justInCase;
      final AnotherEnum? echoEnum = await api.callFlutterEchoAnotherNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('multi word nullable enums serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostIntegrationCoreApi();

      const AnEnum sentEnum = AnEnum.fourHundredTwentyTwo;
      final AnEnum? echoEnum = await api.callFlutterEchoNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('null enums serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnEnum? sentEnum = null;
      final AnEnum? echoEnum = await api.callFlutterEchoNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });

    testWidgets('null enums serialize and deserialize correctly (again)', (WidgetTester _) async {
      final api = HostIntegrationCoreApi();

      const AnotherEnum? sentEnum = null;
      final AnotherEnum? echoEnum = await api.callFlutterEchoAnotherNullableEnum(sentEnum);
      expect(echoEnum, sentEnum);
    });
  });

  group('Flutter API with suffix', () {
    setUp(() {
      FlutterSmallApi.setUp(_SmallFlutterApi(), messageChannelSuffix: 'suffixOne');
      FlutterSmallApi.setUp(_SmallFlutterApi(), messageChannelSuffix: 'suffixTwo');
    });

    testWidgets('echo string succeeds with suffix with multiple instances', (_) async {
      final api = HostIntegrationCoreApi();
      const sentObject = "I'm a computer";
      final String echoObject = await api.callFlutterSmallApiEchoString(sentObject);
      expect(echoObject, sentObject);
    });
  });

  testWidgets('Unused data class still generate', (_) async {
    final unused = UnusedClass();
    expect(unused, unused);
  });

  /// Task queues

  testWidgets('non-task-queue handlers run on a the main thread', (_) async {
    final api = HostIntegrationCoreApi();
    expect(await api.defaultIsMainThread(), true);
  });

  testWidgets('task queue handlers run on a background thread', (_) async {
    final api = HostIntegrationCoreApi();
    // Currently only Android and iOS have task queue support. See
    // https://github.com/flutter/flutter/issues/93945
    // Rather than skip the test, this changes the expectation, so that there
    // is test coverage of the code path, even though the actual backgrounding
    // doesn't happen. This is especially important for macOS, which may need to
    // share generated code with iOS, falling back to the main thread since
    // background is not supported.
    final bool taskQueuesSupported =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    expect(await api.taskQueueIsBackgroundThread(), taskQueuesSupported);
  });

  testWidgets('async task queue handlers run on a background thread', (_) async {
    final api = HostIntegrationCoreApi();
    // `@async` is callback-style in golubets (not Swift async/await), so like the
    // sync case it relies on engine TaskQueue support, which macOS lacks.
    final bool taskQueuesSupported =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    expect(await api.asyncTaskQueueIsBackgroundThread(), taskQueuesSupported);
  });

  /// HostApi streams

  const streamSupported = <TargetGenerator>[TargetGenerator.kotlin, TargetGenerator.swift];

  group('HostApi Stream<T>', () {
    testWidgets('streams typed parameters and concurrent subscriptions without clobbering', (
      WidgetTester _,
    ) async {
      final api = StreamHostTestApi();
      final List<List<int>> results = await Future.wait<List<int>>(<Future<List<int>>>[
        api.streamNumbers(count: 4, start: 10).toList(),
        api.streamNumbers(count: 3, start: 50).toList(),
      ]);
      expect(results[0], <int>[10, 11, 12, 13]);
      expect(results[1], <int>[50, 51, 52]);
    }, skip: !streamSupported.contains(targetGenerator));

<<<<<<< HEAD
  testWidgets('event channel handles extended sealed classes', (_) async {
    final completer = Completer<void>();
    var count = 0;
    final Stream<PlatformEvent> events = streamEvents();
    events.listen((PlatformEvent event) {
      switch (event) {
        case IntEvent():
          expect(event.value, 1);
          expect(count, 0);
          count++;
        case StringEvent():
          expect(event.value, 'string');
          expect(count, 1);
          count++;
        case BoolEvent():
          expect(event.value, false);
          expect(count, 2);
          count++;
        case DoubleEvent():
          expect(event.value, 3.14);
          expect(count, 3);
          count++;
        case ObjectsEvent():
          expect(event.value, true);
          expect(count, 4);
          count++;
        case EnumEvent():
          expect(event.value, EventEnum.fortyTwo);
          expect(count, 5);
          count++;
        case ClassEvent():
          expect(event.value.aNullableInt, 0);
          expect(count, 6);
          count++;
        case EmptyEvent():
          expect(count, 7);
          completer.complete();
||||||| 1799e4bd21d8f48e80fd843d2d84495c91ba6089
  testWidgets('event channel handles extended sealed classes', (_) async {
    final completer = Completer<void>();
    var count = 0;
    final Stream<PlatformEvent> events = streamEvents();
    events.listen((PlatformEvent event) {
      switch (event) {
        case IntEvent():
          expect(event.value, 1);
          expect(count, 0);
          count++;
        case StringEvent():
          expect(event.value, 'string');
          expect(count, 1);
          count++;
        case BoolEvent():
          expect(event.value, false);
          expect(count, 2);
          count++;
        case DoubleEvent():
          expect(event.value, 3.14);
          expect(count, 3);
          count++;
        case ObjectsEvent():
          expect(event.value, true);
          expect(count, 4);
          count++;
        case EnumEvent():
          expect(event.value, EventEnum.fortyTwo);
          expect(count, 5);
          count++;
        case ClassEvent():
          expect(event.value.aNullableInt, 0);
          expect(count, 6);
          count++;
        case EmptyEvent():
          expect(count, 7);
          count++;
          completer.complete();
=======
    testWidgets('streams sealed classes and nullable values', (WidgetTester _) async {
      final api = StreamHostTestApi();
      final List<PlatformEvent> events = await api.streamPlatformEvents().toList();
      expect(events, hasLength(8));
      expect(events[0], isA<IntEvent>().having((IntEvent e) => e.value, 'value', 1));
      expect(events[1], isA<StringEvent>().having((StringEvent e) => e.value, 'value', 'string'));
      expect(events[2], isA<BoolEvent>().having((BoolEvent e) => e.value, 'value', false));
      expect(events[3], isA<DoubleEvent>().having((DoubleEvent e) => e.value, 'value', 3.14));
      expect(events[4], isA<ObjectsEvent>().having((ObjectsEvent e) => e.value, 'value', true));
      expect(
        events[5],
        isA<EnumEvent>().having((EnumEvent e) => e.value, 'value', EventEnum.fortyTwo),
      );
      expect(
        events[6],
        isA<ClassEvent>().having((ClassEvent e) => e.value.aNullableInt, 'aNullableInt', 0),
      );
      expect(events[7], isA<EmptyEvent>());

      final List<int?> nullableInts = await api.streamNullableInts().toList();
      expect(nullableInts, <int?>[1, null, 2]);
    }, skip: !streamSupported.contains(targetGenerator));

    Future<int> waitForCancelledCount(StreamHostTestApi api) async {
      for (var attempt = 0; attempt < 100; attempt++) {
        final int count = await api.getCancelledStreamCount();
        if (count >= 1) {
          return count;
        }
        await Future<void>.delayed(const Duration(milliseconds: 50));
>>>>>>> c9f867f4665e58b9e2cba58db70c2e893db08b3b
      }
      return api.getCancelledStreamCount();
    }

    testWidgets('propagates custom PlatformException from stream', (WidgetTester _) async {
      final api = StreamHostTestApi();
      final receivedBeforeError = <int>[];
      Object? caughtError;
      final doneCompleter = Completer<void>();
      api
          .streamError(true)
          .listen(
            receivedBeforeError.add,
            onError: (Object e) {
              caughtError = e;
            },
            onDone: doneCompleter.complete,
          );
      await doneCompleter.future;
      expect(receivedBeforeError, <int>[1]);
      expect(
        caughtError,
        isA<PlatformException>()
            .having((PlatformException e) => e.code, 'code', 'error_code')
            .having((PlatformException e) => e.message, 'message', 'error_message')
            .having((PlatformException e) => e.details, 'details', 'error_details'),
      );
    }, skip: !streamSupported.contains(targetGenerator));

    testWidgets('propagates non-custom platform exception from stream', (WidgetTester _) async {
      final api = StreamHostTestApi();
      final receivedBeforeError = <int>[];
      Object? caughtError;
      final doneCompleter = Completer<void>();
      api
          .streamError(false)
          .listen(
            receivedBeforeError.add,
            onError: (Object e) {
              caughtError = e;
            },
            onDone: doneCompleter.complete,
          );
      await doneCompleter.future;
      expect(receivedBeforeError, <int>[1]);
      expect(caughtError, isA<PlatformException>());
    }, skip: !streamSupported.contains(targetGenerator));

    testWidgets('cancels native stream cleanly on mid-stream take', (WidgetTester _) async {
      final api = StreamHostTestApi();
      await api.resetCancelledStreamCount();
      final List<int> partial = await api.streamNumbers(count: 500, start: 1).take(2).toList();
      expect(partial, <int>[1, 2]);
      expect(await waitForCancelledCount(api), greaterThanOrEqualTo(1));
    }, skip: !streamSupported.contains(targetGenerator));

    testWidgets('isolates stream routing by messageChannelSuffix', (WidgetTester _) async {
      final apiOne = StreamHostTestApi(messageChannelSuffix: '1');
      final apiTwo = StreamHostTestApi(messageChannelSuffix: '2');
      expect(await apiOne.streamNumbers(count: 2, start: 5).toList(), <int>[105, 106]);
      expect(await apiTwo.streamNumbers(count: 2, start: 5).toList(), <int>[205, 206]);
    }, skip: !streamSupported.contains(targetGenerator));

    testWidgets('streams and cancels @asyncCallback host stream', (WidgetTester _) async {
      final api = StreamHostTestApi();
      await api.resetCancelledStreamCount();
      expect(await api.streamViaCallback('item', 3).toList(), <String>[
        'item:0',
        'item:1',
        'item:2',
      ]);
      expect(await waitForCancelledCount(api), 1);
      await api.resetCancelledStreamCount();
      expect(await api.streamViaCallback('cut', 200).take(2).toList(), <String>['cut:0', 'cut:1']);
      expect(await waitForCancelledCount(api), greaterThanOrEqualTo(1));
    }, skip: !streamSupported.contains(targetGenerator));

    testWidgets('streams nullable enum map parameter for null and non-null maps', (
      WidgetTester _,
    ) async {
      final api = StreamHostTestApi();
      expect(await api.streamNullableEnumMap(null).toList(), <String?>[null]);
      expect(
        await api.streamNullableEnumMap(<EventEnum?, String?>{
          EventEnum.one: 'a',
          EventEnum.two: null,
        }).toList(),
        <String?>['count:2'],
      );
    }, skip: !streamSupported.contains(targetGenerator));
  });

  testWidgets('sealed subclasses serialize and deserialize correctly', (WidgetTester _) async {
    final events = <PlatformEvent>[
      IntEvent(value: regularInt),
      IntEvent(value: biggerThanBigInt),
      DoubleEvent(value: 2.0694),
      BoolEvent(value: true),
      BoolEvent(value: false),
      StringEvent(value: 'default'),
      ObjectsEvent(value: true),
      EnumEvent(value: EventEnum.fortyTwo),
      ClassEvent(value: genericEventAllNullableTypesWithoutRecursion),
      EmptyEvent(),
    ];

    final api = SealedClassApi();

    for (final sentEvent in events) {
      final PlatformEvent receivedEvent = await api.echo(sentEvent);
      expect(receivedEvent, equals(sentEvent));
    }
  }, skip: !eventChannelSupported.contains(targetGenerator));

  testWidgets('constants are generated correctly', (WidgetTester _) async {
    expect(aStringConstant, 'stringConstantValue');
    expect(aStringConstantWithEscapes, r'''string\'\"\$ConstantValue''');
    expect(anIntConstant, 42);
    expect(aDoubleConstant, 3.14);
    expect(aBoolConstant, true);
  });

  test('nested kotlin sealed classes serialize and deserialize correctly', () async {
    final api = KotlinNestedSealedApi();

    final states = <SomeState>[Loading(progress: 42), Success(data: 'ok'), Error(code: 7)];

    for (final sentState in states) {
      final SomeState receivedState = await api.echo(sentState);
      expect(receivedState, equals(sentState));
    }
  }, skip: targetGenerator != TargetGenerator.kotlin);

  const targetSupportsGenerics = <TargetGenerator>[TargetGenerator.kotlin, TargetGenerator.swift];

  // Generic API tests
  group('Host Generic API tests', skip: !targetSupportsGenerics.contains(targetGenerator), () {
    final api = HostGenericApi();

    testWidgets('generic container int echo works', (WidgetTester _) async {
      const input = GenericContainer<int>(value: 42, values: <int>[1, 2, 3]);

      final GenericContainer<int> result = await api.echoGenericInt(input);
      expect(result.value, equals(input.value));
      expect(result.values, equals(input.values));
    });

    testWidgets('generic container string echo works', (WidgetTester _) async {
      const input = GenericContainer<String>(value: 'test', values: <String>['a', 'b', 'c']);
      final GenericContainer<String> result = await api.echoGenericString(input);
      expect(result.value, equals(input.value));
      expect(result.values, equals(input.values));
    });

    testWidgets('generic container double echo works', (WidgetTester _) async {
      const input = GenericContainer<double>(value: 3.14, values: <double>[1.0, 2.0, 3.0]);
      final GenericContainer<double> result = await api.echoGenericDouble(input);
      expect(result.value, equals(input.value));
      expect(result.values, equals(input.values));
    });

    testWidgets('generic container bool echo works', (WidgetTester _) async {
      const input = GenericContainer<bool>(value: true, values: <bool>[true, false, true]);
      final GenericContainer<bool> result = await api.echoGenericBool(input);
      expect(result.value, equals(input.value));
      expect(result.values, equals(input.values));
    });

    testWidgets('generic container enum echo works', (WidgetTester _) async {
      const input = GenericContainer<GenericsAnEnum>(
        value: GenericsAnEnum.fortyTwo,
        values: <GenericsAnEnum>[GenericsAnEnum.one, GenericsAnEnum.two, GenericsAnEnum.three],
      );
      final GenericContainer<GenericsAnEnum> result = await api.echoGenericEnum(input);
      expect(result.value, equals(input.value));
      expect(result.values, equals(input.values));
    });

    testWidgets('generic container nullable int echo works', (WidgetTester _) async {
      const input = GenericContainer<int?>(value: 42, values: <int?>[1, null, 3]);
      final GenericContainer<int?> result = await api.echoGenericNullableInt(input);
      expect(result.value, equals(input.value));
      expect(result.values, equals(input.values));
    });

    testWidgets('generic container nullable string echo works', (WidgetTester _) async {
      const input = GenericContainer<String?>(value: 'test', values: <String?>['a', null, 'c']);
      final GenericContainer<String?> result = await api.echoGenericNullableString(input);
      expect(result.value, equals(input.value));
      expect(result.values, equals(input.values));
    });

    testWidgets('generic pair string-int echo works', (WidgetTester _) async {
      const input = GenericPair<String, int>(
        first: 'hello',
        second: 42,
        map: <String, int>{'key1': 1, 'key2': 2},
      );
      final GenericPair<String, int> result = await api.echoGenericPairStringInt(input);
      expect(result.first, equals(input.first));
      expect(result.second, equals(input.second));
      expect(result.map, equals(input.map));
    });

    testWidgets('generic pair int-string echo works', (WidgetTester _) async {
      const input = GenericPair<int, String>(
        first: 42,
        second: 'hello',
        map: <int, String>{1: 'one', 2: 'two'},
      );
      final GenericPair<int, String> result = await api.echoGenericPairIntString(input);
      expect(result.first, equals(input.first));
      expect(result.second, equals(input.second));
      expect(result.map, equals(input.map));
    });

    testWidgets('generic pair double-bool echo works', (WidgetTester _) async {
      final input = GenericPair<double, bool>(
        first: 3.14,
        second: true,
        map: <double, bool>{1.0: true, 2.0: false},
      );
      final GenericPair<double, bool> result = await api.echoGenericPairDoubleBool(input);
      expect(result.first, equals(input.first));
      expect(result.second, equals(input.second));
      expect(result.map, equals(input.map));
    });

    testWidgets('nested generic string-int-double echo works', (WidgetTester _) async {
      const input = NestedGeneric<String, int, double>(
        container: GenericContainer<String>(value: 'test', values: <String>['a', 'b']),
        pairs: <GenericPair<int, double>>[
          GenericPair<int, double>(first: 1, second: 1.0, map: <int, double>{1: 1.0, 2: 2.0}),
        ],
        nestedMap: <String, GenericContainer<int>>{
          'key': GenericContainer<int>(value: 42, values: <int>[1, 2, 3]),
        },
        listOfMaps: <Map<int, double>>[
          <int, double>{1: 1.0, 2: 2.0},
        ],
      );
      final NestedGeneric<String, int, double> result = await api.echoNestedGenericStringIntDouble(
        input,
      );
      expect(result.container.value, equals(input.container.value));
      expect(result.container.values, equals(input.container.values));
      expect(result.pairs.length, equals(input.pairs.length));
      expect(result.nestedMap.length, equals(input.nestedMap.length));
      expect(result.listOfMaps.length, equals(input.listOfMaps.length));
    });

    testWidgets('generic typed list in Either works', (WidgetTester _) async {
      const input = Right<GenericsAnEnum, List<SimpleStringContainer>>(
        value: [
          SimpleStringContainer(id: '1', name: 'first'),
          SimpleStringContainer(id: '2', name: 'second'),
        ],
      );

      final Either<GenericsAnEnum, List<SimpleStringContainer>> result = await api
          .echoFlutterReturnEitherGenericEnumOrListStringContainer(input);
      expect(result, isA<Right<GenericsAnEnum, List<SimpleStringContainer>>>());
    });

    testWidgets('generic list container echo works', (WidgetTester _) async {
      final input = <GenericContainer<int>>[
        const GenericContainer<int>(value: 1, values: <int>[1, 2]),
        const GenericContainer<int>(value: 2, values: <int>[3, 4]),
      ];
      final List<GenericContainer<int>> result = await api.echoListGenericContainer(input);
      expect(result.length, equals(input.length));
      for (var i = 0; i < result.length; i++) {
        expect(result[i].value, equals(input[i].value));
        expect(result[i].values, equals(input[i].values));
      }
    });

    testWidgets('generic list pair echo works', (WidgetTester _) async {
      final input = <GenericPair<String, int>>[
        const GenericPair<String, int>(first: 'a', second: 1, map: <String, int>{'x': 1}),
        const GenericPair<String, int>(first: 'b', second: 2, map: <String, int>{'y': 2}),
      ];
      final List<GenericPair<String, int>> result = await api.echoListGenericPair(input);
      expect(result.length, equals(input.length));
      for (var i = 0; i < result.length; i++) {
        expect(result[i].first, equals(input[i].first));
        expect(result[i].second, equals(input[i].second));
        expect(result[i].map, equals(input[i].map));
      }
    });

    testWidgets('generic map container echo works', (WidgetTester _) async {
      final input = <String, GenericContainer<int>>{
        'key1': const GenericContainer<int>(value: 1, values: <int>[1, 2]),
        'key2': const GenericContainer<int>(value: 2, values: <int>[3, 4]),
      };
      final Map<String, GenericContainer<int>> result = await api.echoMapGenericContainer(input);
      expect(result.length, equals(input.length));
      for (final String key in input.keys) {
        expect(result[key]?.value, equals(input[key]?.value));
        expect(result[key]?.values, equals(input[key]?.values));
      }
    });

    testWidgets('generic map pair echo works', (WidgetTester _) async {
      final input = <int, GenericPair<String, double>>{
        1: const GenericPair<String, double>(
          first: 'a',
          second: 1.0,
          map: <String, double>{'x': 1.0},
        ),
        2: const GenericPair<String, double>(
          first: 'b',
          second: 2.0,
          map: <String, double>{'y': 2.0},
        ),
      };
      final Map<int, GenericPair<String, double>> result = await api.echoMapGenericPair(input);
      expect(result.length, equals(input.length));
      for (final int key in input.keys) {
        expect(result[key]?.first, equals(input[key]?.first));
        expect(result[key]?.second, equals(input[key]?.second));
        expect(result[key]?.map, equals(input[key]?.map));
      }
    });

    testWidgets('async generic int echo works', (WidgetTester _) async {
      const input = GenericContainer<int>(value: 42, values: <int>[1, 2, 3]);
      final GenericContainer<int> result = await api.echoAsyncGenericInt(input);
      expect(result.value, equals(input.value));
      expect(result.values, equals(input.values));
    });

    testWidgets('async nested generic echo works', (WidgetTester _) async {
      const input = NestedGeneric<String, int, double>(
        container: GenericContainer<String>(value: 'test', values: <String>['a']),
        pairs: <GenericPair<int, double>>[
          GenericPair<int, double>(first: 1, second: 1.0, map: <int, double>{1: 1.0}),
        ],
        nestedMap: <String, GenericContainer<int>>{
          'key': GenericContainer<int>(value: 42, values: <int>[1]),
        },
        listOfMaps: <Map<int, double>>[
          <int, double>{1: 1.0},
        ],
      );
      final NestedGeneric<String, int, double> result = await api.echoAsyncNestedGeneric(input);
      expect(result.container.value, equals(input.container.value));
    });

    testWidgets('either generic container echo works', (WidgetTester _) async {
      const Either<GenericContainer<int>, GenericContainer<String>> input =
          Left<GenericContainer<int>, GenericContainer<String>>(
            value: GenericContainer<int>(value: 42, values: <int>[1, 2, 3]),
          );
      final Either<GenericContainer<int>, GenericContainer<String>> result = await api
          .echoEitherGenericIntOrString(input);
      expect(result, isA<Left<GenericContainer<int>, GenericContainer<String>>>());
      final leftResult = result as Left<GenericContainer<int>, GenericContainer<String>>;
      expect(leftResult.value.value, equals(42));
      expect(leftResult.value.values, equals(<int>[1, 2, 3]));
    });

    testWidgets('either generic pair echo works', (WidgetTester _) async {
      const Either<GenericPair<String, int>, GenericPair<int, String>> input =
          Right<GenericPair<String, int>, GenericPair<int, String>>(
            value: GenericPair<int, String>(
              first: 42,
              second: 'test',
              map: <int, String>{1: 'one'},
            ),
          );
      final Either<GenericPair<String, int>, GenericPair<int, String>> result = await api
          .echoEitherGenericPairStringIntOrIntString(input);
      expect(result, isA<Right<GenericPair<String, int>, GenericPair<int, String>>>());
      final rightResult = result as Right<GenericPair<String, int>, GenericPair<int, String>>;
      expect(rightResult.value.first, equals(42));
      expect(rightResult.value.second, equals('test'));
    });

    // GenericsAllNullableTypesTyped tests
    testWidgets('typed nullable string-int-double echo works', (WidgetTester _) async {
      final input = GenericsAllNullableTypesTyped<String, int, double>(
        aNullableInt: 42,
        aNullableInt64: 64,
        aNullableDouble: 3.14,
        aNullableByteArray: Uint8List.fromList(<int>[1, 2, 3]),
        aNullable4ByteArray: Int32List.fromList(<int>[4, 5, 6]),
        aNullable8ByteArray: Int64List.fromList(<int>[7, 8, 9]),
        aNullableFloatArray: Float64List.fromList(<double>[1.1, 2.2, 3.3]),
        aNullableEnum: GenericsAnEnum.fortyTwo,
        anotherNullableEnum: GenericsAnotherEnum.justInCase,
        aNullableString: 'test',
        aNullableObject: 'object',
        stringList: <String?>['a', null, 'c'],
        intList: <double?>[1.0, null, 3.0],
        doubleList: <int?>[1, null, 3],
        boolList: <String?>[null, 'b'],
        enumList: <double?>[4.0, 5.0],
        objectList: <int?>[6, 7],
        listList: <List<int?>?>[
          <int?>[1, 2],
        ],
        mapList: <Map<String?, double?>?>[
          <String?, double?>{'k': 1.0},
        ],
        recursiveClassList: <GenericsAllNullableTypes?>[null],
        map: <String?, String?>{'key': 'value'},
        stringMap: <String?, String?>{'s1': 's2'},
        intMap: <double?, int?>{1.0: 10},
        enumMap: <GenericsAnEnum?, GenericsAnEnum?>{GenericsAnEnum.one: GenericsAnEnum.two},
        objectMap: <Object?, Object?>{'obj': 'val'},
        listMap: <int?, List<int?>?>{
          1: <int?>[1, 2],
        },
        mapMap: <int?, Map<int?, int?>?>{
          1: <int?, int?>{2: 3},
        },
        recursiveClassMap: <int?, GenericsAllNullableTypes?>{1: null},
      );
      final GenericsAllNullableTypesTyped<String, int, double> result = await api
          .echoTypedNullableStringIntDouble(input);
      expect(result.aNullableBool, equals(input.aNullableBool));
      expect(result.aNullableString, equals(input.aNullableString));
      expect(result.aNullableInt, equals(input.aNullableInt));
      expect(result.aNullableDouble, equals(input.aNullableDouble));
    });

    testWidgets('typed nullable int-string-bool echo works', (WidgetTester _) async {
      final input = GenericsAllNullableTypesTyped<int, String, bool>();
      final GenericsAllNullableTypesTyped<int, String, bool> result = await api
          .echoTypedNullableIntStringBool(input);
      expect(result.aNullableBool, isNull);
      expect(result.aNullableString, isNull);
      expect(result.aNullableInt, isNull);
      expect(result.aNullableDouble, isNull);
    });

    testWidgets('typed nullable enum-double-string echo works', (WidgetTester _) async {
      final input = GenericsAllNullableTypesTyped<GenericsAnEnum, double, String>(
        aNullableBool: false,
        aNullableInt: 100,
        aNullableInt64: 200,
        aNullableDouble: 2.71,
        aNullableByteArray: Uint8List.fromList(<int>[9, 8, 7]),
        aNullable4ByteArray: Int32List.fromList(<int>[6, 5, 4]),
        aNullable8ByteArray: Int64List.fromList(<int>[3, 2, 1]),
        aNullableFloatArray: Float64List.fromList(<double>[4.4, 5.5]),
        aNullableEnum: GenericsAnEnum.three,
        anotherNullableEnum: GenericsAnotherEnum.justInCase,
        aNullableString: 'enum-test',
        aNullableObject: 42,
        list: <GenericsAnEnum?>[GenericsAnEnum.one],
        intList: <String?>[null, 'test'],
        doubleList: <double?>[9.9, 8.8],
        boolList: <GenericsAnEnum?>[GenericsAnEnum.two],
        enumList: <String?>['x', 'y'],
        objectList: <double?>[7.7],
        listList: <List<double?>?>[
          <double?>[1.1],
        ],
        mapList: <Map<GenericsAnEnum?, String?>?>[
          <GenericsAnEnum?, String?>{GenericsAnEnum.one: 'test'},
        ],
        recursiveClassList: <GenericsAllNullableTypes?>[null],
        map: <GenericsAnEnum?, GenericsAnEnum?>{GenericsAnEnum.one: GenericsAnEnum.two},
        stringMap: <GenericsAnEnum?, GenericsAnEnum?>{
          GenericsAnEnum.three: GenericsAnEnum.fortyTwo,
        },
        intMap: <String?, double?>{'pi': 3.14},
        enumMap: <GenericsAnEnum?, GenericsAnEnum?>{GenericsAnEnum.one: GenericsAnEnum.two},
        objectMap: <Object?, Object?>{'key': 123},
        listMap: <int?, List<double?>?>{
          2: <double?>[2.2, 3.3],
        },
        mapMap: <int?, Map<double?, double?>?>{
          3: <double?, double?>{1.1: 2.2},
        },
        recursiveClassMap: <int?, GenericsAllNullableTypes?>{2: null},
      );
      final GenericsAllNullableTypesTyped<GenericsAnEnum, double, String> result = await api
          .echoTypedNullableEnumDoubleString(input);
      expect(result.aNullableBool, equals(input.aNullableBool));
      expect(result.aNullableString, equals(input.aNullableString));
      expect(result.aNullableEnum, equals(input.aNullableEnum));
    });

    testWidgets('generic container with typed nullable echo works', (WidgetTester _) async {
      final typedInput = GenericsAllNullableTypesTyped<String, int, double>(
        aNullableBool: true,
        aNullableInt: 42,
        aNullableInt64: 64,
        aNullableDouble: 3.14,
        aNullableByteArray: Uint8List.fromList(<int>[1]),
        aNullable4ByteArray: Int32List.fromList(<int>[2]),
        aNullable8ByteArray: Int64List.fromList(<int>[3]),
        aNullableFloatArray: Float64List.fromList(<double>[4.0]),
        aNullableEnum: GenericsAnEnum.one,
        anotherNullableEnum: GenericsAnotherEnum.justInCase,
        aNullableString: 'container-test',
        aNullableObject: 'obj',
        stringList: <String?>['test'],
        intList: <double?>[1.0],
        doubleList: <int?>[2],
        boolList: <String?>[null],
        enumList: <double?>[3.0],
        objectList: <int?>[4],
        stringMap: <String?, String?>{'k': 'v'},
        enumMap: <GenericsAnEnum?, GenericsAnEnum?>{},
      );
      final input = GenericContainer<GenericsAllNullableTypesTyped<String, int, double>>(
        value: typedInput,
        values: <GenericsAllNullableTypesTyped<String, int, double>>[typedInput],
      );
      final GenericContainer<GenericsAllNullableTypesTyped<String, int, double>> result = await api
          .echoGenericContainerTypedNullable(input);
      expect(result.value?.aNullableString, equals(typedInput.aNullableString));
      expect(result.values.length, equals(input.values.length));
    });

    testWidgets('list of typed nullable echo works', (WidgetTester _) async {
      final typed1 = GenericsAllNullableTypesTyped<String, int, double>(
        aNullableBool: true,
        aNullableInt: 1,
        aNullableInt64: 2,
        aNullableDouble: 1.0,
        aNullableByteArray: Uint8List.fromList(<int>[1]),
        aNullable4ByteArray: Int32List.fromList(<int>[1]),
        aNullable8ByteArray: Int64List.fromList(<int>[1]),
        aNullableFloatArray: Float64List.fromList(<double>[1.0]),
        aNullableEnum: GenericsAnEnum.one,
        anotherNullableEnum: GenericsAnotherEnum.justInCase,
        aNullableString: 'list-test-1',
        aNullableObject: 'obj1',
        stringList: <String?>['a'],
        intList: <double?>[1.0],
        doubleList: <int?>[1],
        boolList: <String?>['x'],
        enumList: <double?>[1.0],
        objectList: <int?>[1],
        stringMap: <String?, String?>{'a': 'b'},
      );
      final typed2 = GenericsAllNullableTypesTyped<String, int, double>(
        aNullableBool: false,
        aNullableInt: 2,
        aNullableInt64: 3,
        aNullableDouble: 2.0,
        aNullableByteArray: Uint8List.fromList(<int>[2]),
        aNullable4ByteArray: Int32List.fromList(<int>[2]),
        aNullable8ByteArray: Int64List.fromList(<int>[2]),
        aNullableFloatArray: Float64List.fromList(<double>[2.0]),
        aNullableEnum: GenericsAnEnum.two,
        anotherNullableEnum: GenericsAnotherEnum.justInCase,
        aNullableString: 'list-test-2',
        aNullableObject: 'obj2',
        stringList: <String?>['b'],
        intList: <double?>[2.0],
        doubleList: <int?>[2],
        boolList: <String?>['y'],
        enumList: <double?>[2.0],
        objectList: <int?>[2],
        stringMap: <String?, String?>{'c': 'd'},
      );
      final input = <GenericsAllNullableTypesTyped<String, int, double>>[typed1, typed2];
      final List<GenericsAllNullableTypesTyped<String, int, double>> result = await api
          .echoListTypedNullable(input);
      expect(result.length, equals(2));
      expect(result[0].aNullableString, equals('list-test-1'));
      expect(result[1].aNullableString, equals('list-test-2'));
    });

    testWidgets('map with typed nullable echo works', (WidgetTester _) async {
      final typedValue = GenericsAllNullableTypesTyped<int, String, double>(
        aNullableInt: 99,
        aNullableInt64: 100,
        aNullableDouble: 9.99,
        aNullableEnum: GenericsAnEnum.fortyTwo,
        aNullableString: 'map-test',
        aNullableObject: 'map-obj',
        stringList: <int?>[99],
        intList: <double?>[9.99],
        doubleList: <String?>[null],
        boolList: <int?>[99],
        enumList: <double?>[9.99],
        objectList: <String?>['map'],
        stringMap: <int?, int?>{99: 100},
      );
      final input = <String, GenericsAllNullableTypesTyped<int, String, double>>{
        'key1': typedValue,
      };
      final Map<String, GenericsAllNullableTypesTyped<int, String, double>> result = await api
          .echoMapTypedNullable(input);
      expect(result.containsKey('key1'), isTrue);
      expect(result['key1']?.aNullableString, equals('map-test'));
    });

    testWidgets('async typed nullable string-int-double echo works', (WidgetTester _) async {
      final input = GenericsAllNullableTypesTyped<String, int, double>(
        aNullableBool: true,
        aNullableInt: 42,
        aNullableInt64: 64,
        aNullableDouble: 3.14,
        aNullableByteArray: Uint8List.fromList(<int>[1, 2, 3]),
        aNullable4ByteArray: Int32List.fromList(<int>[4, 5, 6]),
        aNullable8ByteArray: Int64List.fromList(<int>[7, 8, 9]),
        aNullableFloatArray: Float64List.fromList(<double>[1.1, 2.2, 3.3]),
        aNullableEnum: GenericsAnEnum.fortyTwo,
        anotherNullableEnum: GenericsAnotherEnum.justInCase,
        aNullableString: 'async-test',
        aNullableObject: 'async-object',
        stringList: <String?>['async'],
        intList: <double?>[1.0],
        doubleList: <int?>[1],
        boolList: <String?>['x'],
        enumList: <double?>[2.0],
        objectList: <int?>[2],
        stringMap: <String?, String?>{'async': 'test'},
      );
      final GenericsAllNullableTypesTyped<String, int, double> result = await api
          .echoAsyncTypedNullableStringIntDouble(input);
      expect(result.aNullableBool, equals(input.aNullableBool));
      expect(result.aNullableString, equals(input.aNullableString));
    });

    testWidgets('async generic container typed nullable echo works', (WidgetTester _) async {
      final typedInput = GenericsAllNullableTypesTyped<String, int, double>(
        aNullableBool: false,
        aNullableInt: 123,
        aNullableInt64: 456,
        aNullableDouble: 7.89,
        aNullableString: 'async-container',
        aNullableObject: 'container-obj',
      );
      final input = GenericContainer<GenericsAllNullableTypesTyped<String, int, double>>(
        value: typedInput,
        values: <GenericsAllNullableTypesTyped<String, int, double>>[typedInput],
      );
      final GenericContainer<GenericsAllNullableTypesTyped<String, int, double>> result = await api
          .echoAsyncGenericContainerTypedNullable(input);
      expect(result.value?.aNullableString, equals('async-container'));
      expect(result.values.length, equals(1));
    });

    testWidgets('GenericDefaults echo works', (WidgetTester _) async {
      final api = HostGenericApi();

      final input = GenericDefaults(
        genericInt: const GenericContainer<int>(value: 100, values: <int>[10, 20, 30]),
        genericString: const GenericContainer<String>(
          value: 'test',
          values: <String>['x', 'y', 'z'],
        ),
        genericDouble: const GenericContainer<double>(value: 2.5, values: <double>[1.1, 2.2, 3.3]),
        genericBool: const GenericContainer<bool>(value: false, values: <bool>[false, true, false]),
        genericPairStringInt: const GenericPair<String, int>(
          first: 'test-key',
          second: 999,
          map: <String, int>{'test': 123, 'another': 456},
        ),
        genericPairIntString: const GenericPair<int, String>(
          first: 777,
          second: 'test-value',
          map: <int, String>{100: 'hundred', 200: 'two-hundred'},
        ),
        nestedGenericDefault: const NestedGeneric<String, int, double>(
          container: GenericContainer<String>(
            value: 'nested-test',
            values: <String>['a', 'b', 'c'],
          ),
          pairs: <GenericPair<int, double>>[
            GenericPair<int, double>(first: 5, second: 5.5, map: <int, double>{5: 5.5, 6: 6.6}),
          ],
          nestedMap: <String, GenericContainer<int>>{
            'test-nested': GenericContainer<int>(value: 55, values: <int>[50, 60, 70]),
          },
          listOfMaps: <Map<int, double>>[
            <int, double>{100: 100.0, 200: 200.0},
          ],
        ),
        genericPairEither: const GenericPair<int, Either<String, int>>(
          first: 0,
          second: Right<String, int>(value: 84),
          map: <int, Either<String, int>>{
            1: Right<String, int>(value: 2),
            2: Left<String, int>(value: 'result'),
          },
        ),
      );

      final GenericDefaults result = await api.echoGenericDefaults(input);

      // Verify GenericContainer<int>
      expect(result.genericInt.value, equals(input.genericInt.value));
      expect(result.genericInt.values, equals(input.genericInt.values));

      // Verify GenericContainer<String>
      expect(result.genericString.value, equals(input.genericString.value));
      expect(result.genericString.values, equals(input.genericString.values));

      // Verify GenericContainer<double>
      expect(result.genericDouble.value, equals(input.genericDouble.value));
      expect(result.genericDouble.values, equals(input.genericDouble.values));

      // Verify GenericContainer<bool>
      expect(result.genericBool.value, equals(input.genericBool.value));
      expect(result.genericBool.values, equals(input.genericBool.values));

      // Verify GenericPair<String, int>
      expect(result.genericPairStringInt.first, equals(input.genericPairStringInt.first));
      expect(result.genericPairStringInt.second, equals(input.genericPairStringInt.second));
      expect(result.genericPairStringInt.map, equals(input.genericPairStringInt.map));

      expect(result.genericPairIntString.first, equals(input.genericPairIntString.first));
      expect(result.genericPairIntString.second, equals(input.genericPairIntString.second));
      expect(result.genericPairIntString.map, equals(input.genericPairIntString.map));

      expect(
        result.nestedGenericDefault.container.value,
        equals(input.nestedGenericDefault.container.value),
      );
      expect(
        result.nestedGenericDefault.pairs.length,
        equals(input.nestedGenericDefault.pairs.length),
      );
      expect(
        result.nestedGenericDefault.pairs[0].first,
        equals(input.nestedGenericDefault.pairs[0].first),
      );
    });

    testWidgets('GenericDefaults returnGenericDefaults works', (WidgetTester _) async {
      final api = HostGenericApi();

      final GenericDefaults result = await api.returnGenericDefaults();

      // Verify default values are returned correctly
      expect(result.genericInt.value, equals(42));
      expect(result.genericInt.values, equals(<int>[1, 2, 3]));

      expect(result.genericString.value, equals('default'));
      expect(result.genericString.values, equals(<String>['a', 'b', 'c']));

      expect(result.genericDouble.value, equals(3.14));
      expect(result.genericDouble.values, equals(<double>[1.0, 2.0, 3.0]));

      expect(result.genericBool.value, equals(true));
      expect(result.genericBool.values, equals(<bool>[true, false, true]));

      expect(result.genericPairStringInt.first, equals('default'));
      expect(result.genericPairStringInt.second, equals(42));
      expect(result.genericPairStringInt.map['key1'], equals(1));
      expect(result.genericPairStringInt.map['key2'], equals(2));

      expect(result.genericPairIntString.first, equals(100));
      expect(result.genericPairIntString.second, equals('value'));

      expect(result.nestedGenericDefault.container.value, equals('nested'));
      expect(result.nestedGenericDefault.container.values, equals(<String>['x', 'y', 'z']));
    });

    testWidgets('GenericDefaults async echo works', (WidgetTester _) async {
      final api = HostGenericApi();

      final input = GenericDefaults();
      final GenericDefaults result = await api.echoAsyncGenericDefaults(input);

      // Verify async echo returns the same values
      expect(result.genericInt.value, equals(input.genericInt.value));
      expect(result.genericString.value, equals(input.genericString.value));
      expect(result.genericDouble.value, equals(input.genericDouble.value));
      expect(result.genericBool.value, equals(input.genericBool.value));
    });
  });

  group('FlutterGenericApi tests', skip: !targetSupportsGenerics.contains(targetGenerator), () {
    setUp(() {
      FlutterGenericApi.setUp(_FlutterGenericApiTestImplementation());
    });

    testWidgets('generic containers serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      const sentContainer = GenericContainer<int>(value: 42, values: <int>[1, 2, 3]);
      final GenericContainer<int> echoContainer = await api.callFlutterEchoGenericInt(
        sentContainer,
      );
      expect(echoContainer.value, sentContainer.value);
      expect(echoContainer.values, sentContainer.values);
    });

    testWidgets('generic string containers serialize and deserialize correctly', (
      WidgetTester _,
    ) async {
      final api = HostGenericApi();

      const sentContainer = GenericContainer<String>(
        value: 'test',
        values: <String>['a', 'b', 'c'],
      );
      final GenericContainer<String> echoContainer = await api.callFlutterEchoGenericString(
        sentContainer,
      );
      expect(echoContainer.value, sentContainer.value);
      expect(echoContainer.values, sentContainer.values);
    });

    testWidgets('generic pairs serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      const sentPair = GenericPair<String, int>(
        first: 'hello',
        second: 42,
        map: <String, int>{'key1': 1, 'key2': 2},
      );
      final GenericPair<String, int> echoPair = await api.callFlutterEchoGenericPairStringInt(
        sentPair,
      );
      expect(echoPair.first, sentPair.first);
      expect(echoPair.second, sentPair.second);
      expect(echoPair.map, sentPair.map);
    });

    testWidgets('generic defaults serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final sentDefaults = GenericDefaults();
      final GenericDefaults echoDefaults = await api.callFlutterEchoGenericDefaults(sentDefaults);
      expect(echoDefaults.genericInt.value, sentDefaults.genericInt.value);
      expect(echoDefaults.genericInt.values, sentDefaults.genericInt.values);
      expect(echoDefaults.genericString.value, sentDefaults.genericString.value);
      expect(echoDefaults.genericString.values, sentDefaults.genericString.values);
    });

    testWidgets('generic defaults int extraction works correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final sentDefaults = GenericDefaults();
      final GenericContainer<int> echoContainer = await api.callFlutterEchoGenericDefaultsInt(
        sentDefaults,
      );
      expect(echoContainer.value, sentDefaults.genericInt.value);
      expect(echoContainer.values, sentDefaults.genericInt.values);
    });

    testWidgets('nested generics serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final sentDefaults = GenericDefaults();
      final NestedGeneric<String, int, double> echoNested = await api
          .callFlutterEchoGenericDefaultsNested(sentDefaults);
      expect(echoNested.container.value, sentDefaults.nestedGenericDefault.container.value);
      expect(echoNested.container.values, sentDefaults.nestedGenericDefault.container.values);
      expect(echoNested.pairs.length, sentDefaults.nestedGenericDefault.pairs.length);
    });

    testWidgets('generic pair either extraction works correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final sentDefaults = GenericDefaults();
      final GenericPair<int, Either<String, int>> echoPair = await api
          .callFlutterEchoGenericDefaultsPairEither(sentDefaults);
      expect(echoPair.first, sentDefaults.genericPairEither.first);
      expect(echoPair.second, sentDefaults.genericPairEither.second);
    });

    testWidgets('typed nullables serialize and deserialize correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final sentTyped = GenericsAllNullableTypesTyped<String, int, double>(
        aNullableString: 'test',
        aNullableInt: 42,
        aNullableDouble: 3.14,
      );
      final GenericsAllNullableTypesTyped<String, int, double> echoTyped = await api
          .callFlutterEchoTypedNullableStringIntDouble(sentTyped);
      expect(echoTyped.aNullableString, sentTyped.aNullableString);
      expect(echoTyped.aNullableInt, sentTyped.aNullableInt);
      expect(echoTyped.aNullableDouble, sentTyped.aNullableDouble);
    });

    testWidgets('typed nullables with different type params work correctly', (
      WidgetTester _,
    ) async {
      final api = HostGenericApi();

      final sentTyped = GenericsAllNullableTypesTyped<int, String, bool>(
        aNullableString: 'typed-test',
        aNullableInt: 99,
        aNullableDouble: 2.71,
      );
      final GenericsAllNullableTypesTyped<int, String, bool> echoTyped = await api
          .callFlutterEchoTypedNullableIntStringBool(sentTyped);
      expect(echoTyped.aNullableString, sentTyped.aNullableString);
      expect(echoTyped.aNullableInt, sentTyped.aNullableInt);
      expect(echoTyped.aNullableDouble, sentTyped.aNullableDouble);
    });

    testWidgets('nested generics with specific types work correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      const sentNested = NestedGeneric<String, int, double>(
        container: GenericContainer<String>(value: 'nested', values: <String>['x', 'y', 'z']),
        pairs: <GenericPair<int, double>>[
          GenericPair<int, double>(first: 1, second: 1.1, map: <int, double>{1: 1.1, 2: 2.2}),
        ],
        nestedMap: <String, GenericContainer<int>>{
          'key': GenericContainer<int>(value: 99, values: <int>[9, 8, 7]),
        },
        listOfMaps: <Map<int, double>>[
          <int, double>{1: 1.0, 2: 2.0},
        ],
      );
      final NestedGeneric<String, int, double> echoNested = await api
          .callFlutterEchoNestedGenericStringIntDouble(sentNested);
      expect(echoNested.container.value, sentNested.container.value);
      expect(echoNested.pairs.length, sentNested.pairs.length);
      expect(echoNested.nestedMap.keys, sentNested.nestedMap.keys);
    });

    testWidgets('generic container typed nullable works correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final sentContainer = GenericContainer<GenericsAllNullableTypesTyped<String, int, double>>(
        value: GenericsAllNullableTypesTyped<String, int, double>(
          aNullableString: 'container',
          aNullableInt: 100,
          aNullableDouble: 2.71,
        ),
        values: <GenericsAllNullableTypesTyped<String, int, double>>[],
      );
      final GenericContainer<GenericsAllNullableTypesTyped<String, int, double>> echoContainer =
          await api.callFlutterEchoGenericContainerTypedNullable(sentContainer);
      expect(echoContainer.value?.aNullableString, sentContainer.value?.aNullableString);
      expect(echoContainer.value?.aNullableInt, sentContainer.value?.aNullableInt);
      expect(echoContainer.values.length, sentContainer.values.length);
    });

    testWidgets('list of generic containers works correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      const sentList = <GenericContainer<int>>[
        GenericContainer<int>(value: 1, values: <int>[1, 2]),
        GenericContainer<int>(value: 2, values: <int>[3, 4]),
      ];
      final List<GenericContainer<int>> echoList = await api.callFlutterEchoListGenericContainer(
        sentList,
      );
      expect(echoList.length, sentList.length);
      expect(echoList[0].value, sentList[0].value);
      expect(echoList[1].values, sentList[1].values);
    });

    testWidgets('list of typed nullables works correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final sentList = <GenericsAllNullableTypesTyped<String, int, double>>[
        GenericsAllNullableTypesTyped<String, int, double>(
          aNullableString: 'first',
          aNullableInt: 1,
          aNullableDouble: 1.0,
        ),
        GenericsAllNullableTypesTyped<String, int, double>(
          aNullableString: 'second',
          aNullableInt: 2,
          aNullableDouble: 2.0,
        ),
      ];
      final List<GenericsAllNullableTypesTyped<String, int, double>> echoList = await api
          .callFlutterEchoListTypedNullable(sentList);
      expect(echoList.length, sentList.length);
      expect(echoList[0].aNullableString, sentList[0].aNullableString);
      expect(echoList[1].aNullableInt, sentList[1].aNullableInt);
    });

    testWidgets('map of generic containers works correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      const sentMap = <String, GenericContainer<int>>{
        'key1': GenericContainer<int>(value: 1, values: <int>[1, 2]),
        'key2': GenericContainer<int>(value: 2, values: <int>[3, 4]),
      };
      final Map<String, GenericContainer<int>> echoMap = await api
          .callFlutterEchoMapGenericContainer(sentMap);
      expect(echoMap.length, sentMap.length);
      expect(echoMap['key1']?.value, sentMap['key1']?.value);
      expect(echoMap['key2']?.values, sentMap['key2']?.values);
    });

    testWidgets('map of typed nullables works correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final sentMap = <String, GenericsAllNullableTypesTyped<int, String, double>>{
        'key1': GenericsAllNullableTypesTyped<int, String, double>(
          aNullableString: 'first-value',
          aNullableInt: 1,
          aNullableDouble: 1.0,
        ),
        'key2': GenericsAllNullableTypesTyped<int, String, double>(
          aNullableString: 'second-value',
          aNullableInt: 2,
          aNullableDouble: 2.0,
        ),
      };
      final Map<String, GenericsAllNullableTypesTyped<int, String, double>> echoMap = await api
          .callFlutterEchoMapTypedNullable(sentMap);
      expect(echoMap.length, sentMap.length);
      expect(echoMap['key1']?.aNullableString, sentMap['key1']?.aNullableString);
      expect(echoMap['key2']?.aNullableInt, sentMap['key2']?.aNullableInt);
    });

    testWidgets('return generic defaults either left works correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final GenericContainer<Either<String, int>> result = await api
          .callFlutterReturnGenericDefaultsEitherLeft();
      expect(result.value, predicate((Left<String, int> v) => v.value == 'default-left'));
      expect(result.values.length, 2);
    });

    testWidgets('return generic defaults either right works correctly', (WidgetTester _) async {
      final api = HostGenericApi();

      final GenericContainer<Either<String, int>> result = await api
          .callFlutterReturnGenericDefaultsEitherRight();
      expect(result.value, predicate((Right<String, int> v) => v.value == 2));
      expect(result.values.length, 2);
    });
  });
}

class _FlutterCallbackApiTestImplementation implements FlutterCallbackCoreApi {
  @override
  Future<void> noop() async {}

  @override
  Future<String> echoString(String aString) async {
    return aString;
  }

  @override
  Future<Object?> throwError() async {
    throw FlutterError('this is an error');
  }

  @override
  Future<void> throwErrorFromVoid() async {
    throw FlutterError('this is an error');
  }
}

/// Test implementation for [FlutterIntegrationCoreApi].
class FlutterApiTestImplementation implements FlutterIntegrationCoreApi {
  @override
  AllTypes echoAllTypes(AllTypes everything) {
    return everything;
  }

  @override
  AllNullableTypes? echoAllNullableTypes(AllNullableTypes? everything) {
    return everything;
  }

  @override
  AllNullableTypesWithoutRecursion? echoAllNullableTypesWithoutRecursion(
    AllNullableTypesWithoutRecursion? everything,
  ) {
    return everything;
  }

  @override
  void noop() {}

  @override
  Object? throwError() {
    throw FlutterError('this is an error');
  }

  @override
  void throwErrorFromVoid() {
    throw FlutterError('this is an error');
  }

  @override
  AllNullableTypes sendMultipleNullableTypes(
    bool? aNullableBool,
    int? aNullableInt,
    String? aNullableString,
  ) {
    return AllNullableTypes(
      aNullableBool: aNullableBool,
      aNullableInt: aNullableInt,
      aNullableString: aNullableString,
    );
  }

  @override
  AllNullableTypesWithoutRecursion sendMultipleNullableTypesWithoutRecursion(
    bool? aNullableBool,
    int? aNullableInt,
    String? aNullableString,
  ) {
    return AllNullableTypesWithoutRecursion(
      aNullableBool: aNullableBool,
      aNullableInt: aNullableInt,
      aNullableString: aNullableString,
    );
  }

  @override
  bool echoBool(bool aBool) => aBool;

  @override
  double echoDouble(double aDouble) => aDouble;

  @override
  int echoInt(int anInt) => anInt;

  @override
  String echoString(String aString) => aString;

  @override
  Uint8List echoUint8List(Uint8List list) => list;

  @override
  List<Object?> echoList(List<Object?> list) => list;

  @override
  List<AnEnum?> echoEnumList(List<AnEnum?> enumList) => enumList;

  @override
  List<AllNullableTypes?> echoClassList(List<AllNullableTypes?> classList) {
    return classList;
  }

  @override
  List<AnEnum> echoNonNullEnumList(List<AnEnum> enumList) => enumList;

  @override
  List<AllNullableTypes> echoNonNullClassList(List<AllNullableTypes> classList) {
    return classList;
  }

  @override
  Map<Object?, Object?> echoMap(Map<Object?, Object?> map) => map;

  @override
  Map<String?, String?> echoStringMap(Map<String?, String?> stringMap) => stringMap;

  @override
  Map<int?, int?> echoIntMap(Map<int?, int?> intMap) => intMap;

  @override
  Map<AnEnum?, AnEnum?> echoEnumMap(Map<AnEnum?, AnEnum?> enumMap) => enumMap;

  @override
  Map<int?, AllNullableTypes?> echoClassMap(Map<int?, AllNullableTypes?> classMap) {
    return classMap;
  }

  @override
  Map<String, String> echoNonNullStringMap(Map<String, String> stringMap) => stringMap;

  @override
  Map<int, int> echoNonNullIntMap(Map<int, int> intMap) => intMap;

  @override
  Map<AnEnum, AnEnum> echoNonNullEnumMap(Map<AnEnum, AnEnum> enumMap) => enumMap;

  @override
  Map<int, AllNullableTypes> echoNonNullClassMap(Map<int, AllNullableTypes> classMap) {
    return classMap;
  }

  @override
  AnEnum echoEnum(AnEnum anEnum) => anEnum;

  @override
  AnotherEnum echoAnotherEnum(AnotherEnum anotherEnum) => anotherEnum;

  @override
  bool? echoNullableBool(bool? aBool) => aBool;

  @override
  double? echoNullableDouble(double? aDouble) => aDouble;

  @override
  int? echoNullableInt(int? anInt) => anInt;

  @override
  List<Object?>? echoNullableList(List<Object?>? list) => list;

  @override
  List<AnEnum?>? echoNullableEnumList(List<AnEnum?>? enumList) => enumList;

  @override
  List<AllNullableTypes?>? echoNullableClassList(List<AllNullableTypes?>? classList) {
    return classList;
  }

  @override
  List<AnEnum>? echoNullableNonNullEnumList(List<AnEnum>? enumList) {
    return enumList;
  }

  @override
  List<AllNullableTypes>? echoNullableNonNullClassList(List<AllNullableTypes>? classList) {
    return classList;
  }

  @override
  Map<Object?, Object?>? echoNullableMap(Map<Object?, Object?>? map) => map;

  @override
  Map<String?, String?>? echoNullableStringMap(Map<String?, String?>? stringMap) {
    return stringMap;
  }

  @override
  Map<int?, int?>? echoNullableIntMap(Map<int?, int?>? intMap) => intMap;

  @override
  Map<AnEnum?, AnEnum?>? echoNullableEnumMap(Map<AnEnum?, AnEnum?>? enumMap) {
    return enumMap;
  }

  @override
  Map<int?, AllNullableTypes?>? echoNullableClassMap(Map<int?, AllNullableTypes?>? classMap) {
    return classMap;
  }

  @override
  Map<String, String>? echoNullableNonNullStringMap(Map<String, String>? stringMap) {
    return stringMap;
  }

  @override
  Map<int, int>? echoNullableNonNullIntMap(Map<int, int>? intMap) {
    return intMap;
  }

  @override
  Map<AnEnum, AnEnum>? echoNullableNonNullEnumMap(Map<AnEnum, AnEnum>? enumMap) {
    return enumMap;
  }

  @override
  Map<int, AllNullableTypes>? echoNullableNonNullClassMap(Map<int, AllNullableTypes>? classMap) {
    return classMap;
  }

  @override
  String? echoNullableString(String? aString) => aString;

  @override
  Uint8List? echoNullableUint8List(Uint8List? list) => list;

  @override
  AnEnum? echoNullableEnum(AnEnum? anEnum) => anEnum;

  @override
  AnotherEnum? echoAnotherNullableEnum(AnotherEnum? anotherEnum) => anotherEnum;

  @override
  Future<void> noopAsync() async {}

  @override
  Future<String> echoAsyncString(String aString) async {
    return aString;
  }

  @override
  Future<bool> isAsyncFlutterApiOnRoot() async {
    return RootIsolateToken.instance != null && ServicesBinding.rootIsolateToken != null;
  }
}

class _SmallFlutterApi implements FlutterSmallApi {
  @override
  String echoString(String aString) {
    return aString;
  }

  @override
  TestMessage echoWrappedList(TestMessage msg) {
    return msg;
  }
}

class _FlutterGenericApiTestImplementation implements FlutterGenericApi {
  @override
  GenericContainer<GenericsAllNullableTypesTyped<String, int, double>>
  echoGenericContainerTypedNullable(
    GenericContainer<GenericsAllNullableTypesTyped<String, int, double>> container,
  ) {
    return container;
  }

  @override
  GenericDefaults echoGenericDefaults(GenericDefaults defaults) {
    return defaults;
  }

  @override
  GenericContainer<int> echoGenericDefaultsInt(GenericDefaults defaults) {
    return defaults.genericInt;
  }

  @override
  NestedGeneric<String, int, double> echoGenericDefaultsNested(GenericDefaults defaults) {
    return defaults.nestedGenericDefault;
  }

  @override
  GenericPair<int, Either<String, int>> echoGenericDefaultsPairEither(GenericDefaults defaults) {
    return defaults.genericPairEither;
  }

  @override
  GenericContainer<int> echoGenericInt(GenericContainer<int> container) {
    return container;
  }

  @override
  GenericPair<String, int> echoGenericPairStringInt(GenericPair<String, int> pair) {
    return pair;
  }

  @override
  GenericContainer<String> echoGenericString(GenericContainer<String> container) {
    return container;
  }

  @override
  List<GenericContainer<int>> echoListGenericContainer(List<GenericContainer<int>> list) {
    return list;
  }

  @override
  List<GenericsAllNullableTypesTyped<String, int, double>> echoListTypedNullable(
    List<GenericsAllNullableTypesTyped<String, int, double>> list,
  ) {
    return list;
  }

  @override
  Map<String, GenericContainer<int>> echoMapGenericContainer(
    Map<String, GenericContainer<int>> map,
  ) {
    return map;
  }

  @override
  Map<String, GenericsAllNullableTypesTyped<int, String, double>> echoMapTypedNullable(
    Map<String, GenericsAllNullableTypesTyped<int, String, double>> map,
  ) {
    return map;
  }

  @override
  NestedGeneric<String, int, double> echoNestedGenericStringIntDouble(
    NestedGeneric<String, int, double> nested,
  ) {
    return nested;
  }

  @override
  GenericsAllNullableTypesTyped<int, String, bool> echoTypedNullableIntStringBool(
    GenericsAllNullableTypesTyped<int, String, bool> typed,
  ) {
    return typed;
  }

  @override
  GenericsAllNullableTypesTyped<String, int, double> echoTypedNullableStringIntDouble(
    GenericsAllNullableTypesTyped<String, int, double> typed,
  ) {
    return typed;
  }

  @override
  GenericContainer<Either<String, int>> returnGenericDefaultsEitherLeft() {
    return const GenericContainer<Either<String, int>>(
      value: Left<String, int>(value: 'default-left'),
      values: <Either<String, int>>[
        Left<String, int>(value: 'left1'),
        Right<String, int>(value: 2),
      ],
    );
  }

  @override
  GenericContainer<Either<String, int>> returnGenericDefaultsEitherRight() {
    return const GenericContainer<Either<String, int>>(
      value: Right<String, int>(value: 2),
      values: <Either<String, int>>[
        Left<String, int>(value: 'left1'),
        Right<String, int>(value: 2),
      ],
    );
  }

  @override
  Either<GenericsAnEnum, List<SimpleStringContainer>>
  echoFlutterReturnEitherGenericEnumOrListStringContainer(
    Either<GenericsAnEnum, List<SimpleStringContainer>> arg,
  ) {
    return arg;
  }
}
