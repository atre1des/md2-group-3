
# 📱 UniRate — Global University & Professor Rating Platform

## 👥 Team Member Roles

Abildinova Damira — Architect / Tech Lead
* Designed overall application architecture (feature-first clean architecture)
* Implemented dependency injection (Riverpod / get_it)
* Set up CI/CD pipeline (GitHub Actions)
* Contributed to core modules (networking, error handling)

Nakypbek Aigerim — Backend / Data Engineer / Tech Lead
* Designed Firestore database schema and security rules
* Implemented Firebase integration (Auth, Firestore)
* Built repository implementations and data layer
* Integrated REST APIs using Dio

Baltabaev Inayat — UI/UX Support
* Contributed minor UI components and styling adjustments
* Assisted with testing and debugging

Amangeldy Damir — Testing & Documentation Support
* Assisted with writing test cases
* Contributed to README and documentation

Kairbekov Amirlan — General Support
* Participated in discussions and testing
* Double-checked all code
* Went over all the documentation

---

## 🧩 Problem Statement

Students often lack access to reliable, centralized information about universities, courses, and instructors. Existing solutions are fragmented, limited to specific regions, or unavailable in many countries (including Kazakhstan). As a result, students make academic decisions without transparent feedback from peers.

---

## 💡 Solution Overview

**UniRate** is a cross-platform mobile application built with Flutter that enables students to:

* Discover universities worldwide
* Locate nearby institutions using geolocation
* View and submit ratings and reviews for professors
* Explore course-related feedback in a structured and user-friendly way

The app combines **public data sources** with **user-generated content** to create a scalable and globally applicable academic review platform.

---

## 🌍 Key Features

### 1. University Discovery (Public API Integration)

* Fetch universities by country using the Hipolabs Universities API
* Search and browse institutions globally
* Filter by country or name

---

### 2. Map-Based Exploration

* Display nearby universities using:

  * Google Maps Platform *or*
  * OpenStreetMap
* Show user location and university markers
* Enable navigation-based discovery

---

### 3. Professor & Course Rating System (Core Functionality)

* Users can:

  * Add professors and courses
  * Submit ratings (e.g., 1–5 stars)
  * Write detailed reviews
* View aggregated ratings and feedback
* Real-time updates using Firebase Firestore

---

### 4. Authentication & User Profiles

* Secure authentication via Firebase:

  * Email/password
  * Google Sign-In
* Each user has:

  * Personal profile
  * Review history

---

### 5. Smart UI & User Experience

* Clean, modern UI with:

  * Light/dark mode
  * Responsive layouts (phone/tablet)
* Loading, error, and empty states handled explicitly
* Optional enhancement: motivational or academic quotes via Quotable API

---

### 6. Offline-First Experience

* Cached data using Hive/Isar
* Users can browse previously loaded data without internet
* Connectivity status indicator

---

## 🏗️ Technical Architecture

The application follows **Clean Architecture** principles:

* **Presentation Layer**: Flutter UI + Riverpod/BLoC
* **Domain Layer**: Entities, use cases, repository interfaces
* **Data Layer**:

  * Firebase Firestore (primary database)
  * Public REST APIs (via Dio)
  * Local cache (Hive/Isar)

Key principles:

* Separation of concerns
* Dependency injection (get_it / Riverpod)
* Scalable and testable structure

---

## 🔌 External API Integration

The app integrates multiple REST APIs to enrich functionality:

1. **University Data API**

   * Hipolabs Universities API
   * Provides global university listings

2. **Maps & Geolocation API**

   * Google Maps Platform or OpenStreetMap
   * Enables location-based discovery

3. *(Optional)* **UI Enhancement API**

   * Quotable API

All APIs are integrated using **Dio with interceptors**, including:

* request logging
* error handling (timeouts, 4xx, 5xx)
* structured response parsing

---

## 🔥 Innovation & Value

* Extends the idea of RateMyProfessors to a **global and scalable context**
* Supports regions where such platforms are unavailable
* Combines **location-based discovery + peer reviews**
* Designed as a **production-grade app**, not a prototype

---

## 🎯 Target Users

* University students
* Prospective applicants
* Exchange (Erasmus) students
* Anyone researching academic institutions

---

## 🚀 Expected Outcome

A fully functional Flutter application that:

* Meets all course technical requirements
* Demonstrates real-world architecture and API integration
* Provides meaningful value to students globally