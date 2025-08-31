import 'package:flutter/material.dart';

// GlobalKey to manage navigation without context (needed for push and pop routes)
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// API connection timeout constants
const int CONNECTION_TIMEOUT = 5000;  // 5 seconds
const int RECEIVE_TIMEOUT = 3000;     // 3 seconds

// Example of storing user's enquiry data (name, email, selected plans)
const String userEnquiryDataKey = "userEnquiryData";  // Key for storing user enquiry data
