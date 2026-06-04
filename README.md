# ✈️ Flight Tracker Advanced — Salesforce LWC

> 🇬🇧 English | 🇫🇷 Français ci-dessous

---

## 🇬🇧 English

Real-time flight tracking application built with Salesforce LWC, displaying live flights over the Geneva / Annemasse region.

### 🚀 Live Demo
Connected to MuleSoft integration syncing real flight data from OpenSky Network every hour.

### Architecture

OpenSky API (GPS) → MuleSoft → Salesforce Flight__c → Apex → LWC + Google Maps

### Stack
- Lightning Web Components (LWC)
- Apex Controllers
- Google Maps JavaScript API
- Salesforce Custom Objects
- SOQL
- Salesforce Triggers + Work Orders
- Custom Notifications (Mobile + Desktop)

### Features
- ✅ Real-time map with GPS positions (Google Maps)
- ✅ Live KPI Dashboard (Total, In Flight, On Ground, Delayed)
- ✅ Advanced filtering (search, company, status)
- ✅ Dynamic sorting by column
- ✅ Pagination.
- ✅ Dark mode Apple-style UI
- ✅ Automatic Work Order creation when flight departs
- ✅ Custom Push Notifications (mobile + desktop)
- ✅ Apex Trigger — detects status change On Ground → In Flight

### Components
| Component | Description |
|---|---|
| `flightTrackerAdvanced` | Main LWC — map + table + KPIs + filters |
| `FlightController` | Apex — SOQL query with GPS fields |
| `FlightTrigger` | Apex Trigger — after update on Flight__c |
| `FlightTriggerHandler` | Apex Handler — Work Order + Notifications |
| `flightMap` | Static Resource — Google Maps iframe |

### Object: Flight__c
| Field | Type | Description |
|---|---|---|
| FlightNumber__c | Text (External ID) | Flight number |
| Compagny__c | Text | Airline company |
| Aircraft_type__c | Text | Aircraft model |
| Origin__c | Text | Departure airport (IATA) |
| Destination__c | Text | Arrival airport (IATA) |
| DepartureDate__c | Date | Departure date |
| ArrivalTime__c | Time | Estimated arrival time |
| Status__c | Text | In Flight ✈️ / On Ground 🛬 |
| Delay__c | Number | Delay in minutes |
| Location__c | Geolocation | Real GPS coordinates |

### Trigger Logic

Flight status: On Ground 🛬 → In Flight ✈️
↓
FlightTriggerHandler:
→ Creates Work Order "Prepare arrival"
☐ Prepare gate
☐ Prepare ground equipment
☐ Notify baggage handling team
☐ Prepare passenger assistance
→ Sends Custom Notification to mobile + desktop

### Deploy
```bash
sf project deploy start --source-dir force-app --target-org <alias>
```

### Prerequisites
- Salesforce org with Field Service enabled (Work Orders)
- Google Maps API Key
- CSP Trusted Sites: maps.googleapis.com + maps.gstatic.com
- Custom Notification Type: Flight_Departure_Alert
- MuleSoft integration (see flight-tracker-mulesoft repo)

---

## 🇫🇷 Français

Application de suivi de vols en temps réel construite avec Salesforce LWC, affichant les vols en direct au-dessus de la région Genève / Annemasse.

### Architecture

API OpenSky (GPS) → MuleSoft → Salesforce Flight__c → Apex → LWC + Google Maps

### Fonctionnalités
- ✅ Carte temps réel avec positions GPS (Google Maps)
- ✅ Dashboard KPI (Total, En vol, Au sol, Retardés)
- ✅ Filtres avancés (recherche, compagnie, statut)
- ✅ Tri dynamique par colonne
- ✅ Pagination
- ✅ Interface dark mode style Apple
- ✅ Création automatique de Work Order au décollage
- ✅ Notifications Push (mobile + desktop)
- ✅ Trigger Apex — détecte changement Au sol → En vol

### Installation
```bash
sf project deploy start --source-dir force-app --target-org <alias>
```

### Prérequis
- Org Salesforce avec Field Service activé
- Clé API Google Maps
- CSP Trusted Sites : maps.googleapis.com + maps.gstatic.com
- Custom Notification Type : Flight_Departure_Alert
- Intégration MuleSoft (voir repo flight-tracker-mulesoft)

---

## 📸 Screenshots

### Live Map — GPS positions
![Live Map](screenshots/map.png)

### Flight Tracker Dashboard
![Dashboard](screenshots/dashboard.png)

### Work Order — Auto created on departure
![Work Order](screenshots/workorder.png)

---

## 🔗 Links
- [Flight Tracker MuleSoft API](https://github.com/KarterKiller/flight-tracker-mulesoft)
- [Flights CRUD API](https://github.com/KarterKiller/flights-crud-api-mulesoft)
- [OpenSky Network API](https://opensky-network.org/apidoc/)
- [Google Maps JavaScript API](https://developers.google.com/maps/documentation/javascript)

