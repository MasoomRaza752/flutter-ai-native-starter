import 'package:flutter/material.dart';

/// Shows [message] in a floating snackbar.
void showMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
