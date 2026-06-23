// lib/data/models/scheme_model.dart

class SchemeMatchRequest {
  final String cropType;
  final String location;
  final double landSizeAcres;
  final String? diseaseOrYieldStatus;
  final int topK;

  SchemeMatchRequest({
    required this.cropType,
    required this.location,
    required this.landSizeAcres,
    this.diseaseOrYieldStatus,
    this.topK = 5,
  });

  Map<String, dynamic> toJson() => {
        'crop_type': cropType,
        'location': location,
        'land_size_acres': landSizeAcres,
        if (diseaseOrYieldStatus != null && diseaseOrYieldStatus!.isNotEmpty)
          'disease_or_yield_status': diseaseOrYieldStatus,
        'top_k': topK,
      };
}

class Scheme {
  final String name;
  final String matchReason;
  final String steps;

  Scheme({
    required this.name,
    required this.matchReason,
    required this.steps,
  });

  factory Scheme.fromJson(Map<String, dynamic> json) {
    return Scheme(
      name: json['Scheme Name'] ?? 'Unknown Scheme',
      matchReason: json['Match Reason'] ?? '',
      steps: json['Steps to Apply'] ?? '',
    );
  }
}

class SchemeMatchResponse {
  final String queryUsed;
  final String aiSummary;
  final List<Scheme> matchedSchemes;

  SchemeMatchResponse({
    required this.queryUsed,
    required this.aiSummary,
    required this.matchedSchemes,
  });

  factory SchemeMatchResponse.fromJson(Map<String, dynamic> json) {
    var schemesList = json['matched_schemes'] as List? ?? [];
    return SchemeMatchResponse(
      queryUsed: json['query_used'] ?? '',
      aiSummary: json['ai_summary'] ?? '',
      matchedSchemes: schemesList.map((s) => Scheme.fromJson(s)).toList(),
    );
  }

  // Fallback Testing Mock if Server Unreachable
  factory SchemeMatchResponse.mock() {
    return SchemeMatchResponse(
      queryUsed: "Rice farmers in Punjab with 2.5 acres.",
      aiSummary: "Based on your inputs, **Pradhan Mantri Fasal Bima Yojana (PMFBY)** is highly recommended due to recent blast disease risks, providing comprehensive crop insurance. Additionally, your land size uniquely qualifies you for direct financial assistance under **PM-KISAN**. The state government of Punjab also offers specific subsidies on fertilizers.",
      matchedSchemes: [
        Scheme(
          name: "Pradhan Mantri Fasal Bima Yojana (PMFBY)",
          matchReason: "Relevant for Rice crops facing potential disease risks, providing insurance coverage against crop failure.",
          steps: "1. Visit the nearest Common Service Centre (CSC) or PMFBY portal.\n2. Submit land records (Khasra/Khatauni).\n3. Provide Aadhaar and bank details.\n4. Pay the nominal premium (2% for Kharif crops).",
        ),
        Scheme(
          name: "PM-KISAN Samman Nidhi",
          matchReason: "Eligible for all landholding farmers (2.5 acres qualifies) for direct income support.",
          steps: "1. Register on the PM-KISAN portal (pmkisan.gov.in).\n2. Upload Aadhaar, land ownership documents.\n3. Complete e-KYC verification locally.",
        ),
      ],
    );
  }
}
