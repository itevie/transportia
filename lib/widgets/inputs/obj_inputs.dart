import 'package:flutter/material.dart';
import 'package:transportia/api/bt_livery.dart';
import 'package:transportia/api/bt_vehicle.dart';
import 'package:transportia/api/bt_vehicle_type.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/api/train_operator.dart';
import 'package:transportia/api/train_class.dart';
import 'package:transportia/api/tx_line.dart';
import 'package:transportia/api/tx_operator.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/widgets/prompts/livery_search.dart';
import 'package:transportia/widgets/prompts/operator_search.dart';
import 'package:transportia/widgets/prompts/route_search.dart';
import 'package:transportia/widgets/prompts/train.dart';
import 'package:transportia/widgets/prompts/train_operator.dart';
import 'package:transportia/widgets/prompts/train_class.dart';
import 'package:transportia/widgets/prompts/user_search.dart';
import 'package:transportia/widgets/prompts/vehicle_search.dart';
import 'package:transportia/widgets/prompts/vehicle_type_search.dart';
import 'package:transportia/widgets/inputs/search_field.dart';
import 'package:transportia/widgets/inputs/search_field_bool.dart';

Widget matchedVehicleInputField(
  BuildContext context,
  bool? current,
  Function(bool?) callback,
) {
  return InputBoolField(
    label: 'Vehicle matched?',
    value: current,
    tristate: true,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget boolInputField(
  BuildContext context,
  String label,
  bool? current,
  Function(bool?) callback,
) {
  return InputBoolField(
    label: label,
    value: current,
    tristate: true,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget trainInputField(
  BuildContext context,
  ApiTrain? current,
  Function(ApiTrain?) callback,
) {
  return InputSelectionField<ApiTrain>(
    label: "Train",
    value: current,
    onSearch: showTrainSearchPrompt,
    displayValue: (value) => value.displayName,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget trainTypeInputField(
  BuildContext context,
  ApiTrainClass? current,
  Function(ApiTrainClass?) callback,
) {
  return InputSelectionField<ApiTrainClass>(
    label: "Class",
    value: current,
    onSearch: showTrainClassSearchPrompt,
    displayValue: (value) => value.name,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget trainOperatorInputField(
  BuildContext context,
  ApiTrainOperator? current,
  Function(ApiTrainOperator?) callback,
) {
  return InputSelectionField<ApiTrainOperator>(
    label: "Operator",
    value: current,
    onSearch: showTrainOperatorSearchPrompt,
    displayValue: (value) => value.name,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget vehicleInputField(
  BuildContext context,
  ApiBtVehicle? current,
  Function(ApiBtVehicle?) callback,
) {
  return InputSelectionField<ApiBtVehicle>(
    label: "Vehicle",
    value: current,
    onSearch: showvehicleSearchPrompt,
    displayValue: (value) => value.displayName,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget vehicleTypeInputField(
  BuildContext context,
  ApiBtVehicleType? current,
  Function(ApiBtVehicleType?) callback,
) {
  return InputSelectionField<ApiBtVehicleType>(
    label: "Vehicle Type",
    value: current,
    onSearch: showVehicleTypeSearchPrompt,
    displayValue: (value) => value.name,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget liveryInputField(
  BuildContext context,
  ApiBtLivery? current,
  Function(ApiBtLivery?) callback,
) {
  return InputSelectionField<ApiBtLivery>(
    label: "Livery",
    value: current,
    onSearch: showLiverySearchPrompt,
    displayValue: (value) => value.name,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget operatorInputField(
  BuildContext context,
  ApiTxOperator? current,
  Function(ApiTxOperator?) callback,
) {
  return InputSelectionField<ApiTxOperator>(
    label: "Operator",
    value: current,
    onSearch: showOperatorSearchPrompt,
    displayValue: (value) => value.displayName,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget routeInputField(
  BuildContext context,
  ApiTxLine? current,
  Function(ApiTxLine?) callback,
) {
  return InputSelectionField<ApiTxLine>(
    label: "Route",
    value: current,
    onSearch: showLinePrompt,
    displayValue: (value) => value.displayName,
    onChanged: (value) {
      callback(value);
    },
  );
}

Widget authorInputField(
  BuildContext context,
  ApiUser? current,
  Function(ApiUser?) callback,
) {
  return InputSelectionField<ApiUser>(
    label: "Author",
    value: current,
    onSearch: showUserSearchPrompt,
    displayValue: (value) => value.username,
    onChanged: (value) {
      callback(value);
    },
  );
}
