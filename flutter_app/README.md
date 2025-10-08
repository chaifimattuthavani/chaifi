# ChaiFi Mobile App

A Flutter mobile application for ChaiFi POS system.

## Features

- Menu browsing with categories and search
- Shopping cart functionality
- Multiple payment methods (Cash, GPay, Split payments, Creditors)
- Admin panel for menu management
- Dashboard with sales summaries and charts
- Data persistence and clearing

## Setup

1. Ensure you have Flutter installed
2. Copy the backend server files and run the server
3. Update `.env` file with correct API base URL
4. Run `flutter pub get`
5. Run `flutter run`

## Backend Integration

This app connects to the existing Node.js/Express backend with MongoDB.

Make sure the backend server is running on the specified API_BASE_URL.