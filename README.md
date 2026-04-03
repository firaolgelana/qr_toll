# 🛣️ Smart Highway QR-Toll System (SHQS)

**SHQS** is a modern, low-cost, software-driven toll collection solution designed to replace traditional manual toll booths. Built with **Flutter**, **Supabase**, and **Clean Architecture**, this system allows drivers to seamlessly check in and out of highway toll gates using QR codes, significantly reducing traffic congestion and human error.

### ✨ Key Features
* **📱 QR-Based Transit:** Scan to enter and exit highway gates—no more physical paper tickets.
* **📍 GPS Anti-Spoofing:** Built-in geolocation validation ensures drivers are physically at the toll gate when scanning.
* **💸 Automated Billing:** Calculates toll fees dynamically based on the exact distance traveled (KM) between entry and exit stations.
* **💳 Digital Wallet:** Integrated wallet system (with UI support for local gateways like Telebirr and CBE Birr) for frictionless payments and digital receipts.
* **🚧 IoT Integration:** Real-time synchronization with ESP32-powered physical barriers that open automatically upon successful payment.
* **🏗️ Clean Architecture:** Highly scalable, maintainable, and testable codebase using Domain-Driven Design and BLoC state management.

### 🛠️ Tech Stack
* **Frontend:** Flutter, Dart, BLoC, GetIt, Mobile Scanner, Geolocator
* **Backend:** Supabase (PostgreSQL, Row Level Security, RPC Functions)
* **IoT Hardware:** ESP32 Microcontroller, Servo Motors
* **Architecture:** Clean Architecture (Domain, Data, Presentation layers)

### 🌍 Impact
Designed specifically for resource-constrained environments and developing nations, SHQS provides an affordable and highly scalable alternative to expensive RFID or ANPR camera infrastructure.