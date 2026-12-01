import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const CryptoSMCApp());
}

class CryptoSMCApp extends StatelessWidget {
  const CryptoSMCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Crypto SMC AI Analyzer',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        primaryColor: const Color(0xFF00E676),
      ),
      home: const AnalyzerHomeScreen(),
    );
  }
}

class AnalyzerHomeScreen extends StatefulWidget {
  const AnalyzerHomeScreen({super.key});

  @override
  State<AnalyzerHomeScreen> createState() => _AnalyzerHomeScreenState();
}

class _AnalyzerHomeScreenState extends State<AnalyzerHomeScreen> {
  final TextEditingController _symbolController = TextEditingController(text: 'BTC/USDT');
  String _selectedTimeframe = '1h';
  bool _isLoading = false;
  Map<String, dynamic>? _analysisData;
  String? _errorMessage;

  final List<String> _timeframes = ['15m', '1h', '4h', '1d'];
  final List<String> _quickCoins = ['BTC/USDT', 'ETH/USDT', 'SOL/USDT', 'XRP/USDT', 'BNB/USDT'];

  Future<void> _fetchAnalysis() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final symbol = _symbolController.text.trim().toUpperCase();
    final url = Uri.parse(
      'https://vercel.app',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data.containsKey('error')) {
          setState(() => _errorMessage = data['error']);
        } else {
          setState(() => _analysisData = data);
        }
      } else {
        setState(() => _errorMessage = 'Server Error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _errorMessage = 'Connection Error. Check your internet.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchAnalysis();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMC & AI Crypto Analyzer', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF161B22),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Coin Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _quickCoins.map((coin) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ActionChip(
                      label: Text(coin),
                      backgroundColor: const Color(0xFF21262D),
                      onPressed: () {
                        _symbolController.text = coin;
                        _fetchAnalysis();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // Search Input & Analyze Button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _symbolController,
                    decoration: InputDecoration(
                      labelText: 'Coin Pair (e.g. BTC/USDT)',
                      filled: true,
                      fillColor: const Color(0xFF161B22),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _isLoading ? null : _fetchAnalysis,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E676),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('ANALYZE', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Timeframe Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _timeframes.map((tf) {
                final isSelected = _selectedTimeframe == tf;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Center(child: Text(tf.toUpperCase())),
                      selected: isSelected,
                      selectedColor: const Color(0xFF00E676),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedTimeframe = tf);
                          _fetchAnalysis();
                        }
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Results Section
            if (_isLoading)
              const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
            else if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                child: Text('Error: $_errorMessage', style: const TextStyle(color: Colors.redAccent)),
              )
            else if (_analysisData != null)
              _buildReportCard(_analysisData!),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> data) {
    final String bias = data['bias'] ?? 'NEUTRAL';
    final bool isBullish = bias.contains('BULLISH');
    final bool isBearish = bias.contains('BEARISH');
    final Color biasColor = isBullish ? Colors.greenAccent : (isBearish ? Colors.redAccent : Colors.orangeAccent);

    final smc = data['smc'] ?? {};
    final setup = data['setup'] ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Price & Bias Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: biasColor.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${data['symbol']} (${data['timeframe']})', style: const TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 4),
              Text('\$${data['price']}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: biasColor.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                child: Text(bias, style: TextStyle(color: biasColor, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Technical & Chart Pattern
        _sectionTitle('Technical & Chart Patterns'),
        _infoTile('RSI (14)', '${data['rsi']}'),
        _infoTile('Chart Pattern', '${data['pattern']}'),
        _infoTile('Key Resistance', '\$${data['resistance']}'),
        _infoTile('Key Support', '\$${data['support']}'),
        const SizedBox(height: 16),

        // Smart Money Concepts (SMC)
        _sectionTitle('Smart Money Concepts (SMC)'),
        _smcRow('Fair Value Gap (FVG)', smc['fvg'] == true),
        _smcRow('Order Block (OB)', smc['order_block'] == true),
        _smcRow('Break of Structure (BOS)', smc['bos'] == true),
        _smcRow('Change of Character (CHoCH)', smc['choch'] == true),
        _smcRow('Liquidity Grab / Sweep', smc['liquidity_grab'] == true),
        const SizedBox(height: 16),

        // Trade Setup (Entry / SL / TP)
        if (setup['entry'] != null) ...[
          _sectionTitle('AI Suggested Trade Setup (1:2 RR)'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                _infoTile('Entry Price', '\$${setup['entry']}'),
                _infoTile('Stop Loss (SL)', '\$${setup['stop_loss']}'),
                _infoTile('Take Profit (TP)', '\$${setup['take_profit']}'),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Text(
          'Disclaimer: For educational purposes only. Not financial advice.',
          style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
