// Core constants — stock universe and starting prices
// Last updated: 2025-07-10

const Map<String, double> kStocks = {
  'RELIANCE': 2942.35,
  'TCS': 3864.20,
  'INFY': 1748.60,
  'HDFCBANK': 1682.45,
  'ICICIBANK': 1296.80,
  'SBIN': 824.15,
  'ITC': 448.70,
  'LT': 3712.25,
  'BHARTIARTL': 1886.50,
  'AXISBANK': 1198.35,
};

// Tick interval in milliseconds — lower = faster feed (configurable)
const int kTickIntervalMs = 900;

// Starting wallet balance
const double kInitialBalance = 1000000.0;
