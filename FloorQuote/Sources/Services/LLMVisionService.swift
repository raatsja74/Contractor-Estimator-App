import SwiftUI
import Foundation

struct AnalysisResult: Codable {
    let surfaceCondition: String
    let notes: String
    let recommendations: String
    let confidenceScore: Double // 0.0 to 1.0
}

class LLMVisionService {
    private let apiKey: String
    private let apiURL = URL(string: "https://api.anthropic.com/v1/messages")!
    
    init(apiKey: String = ProcessInfo.processInfo.environment["CLAUDE_API_KEY"] ?? "") {
        self.apiKey = apiKey
    }
    
    func analyzeFloorPhoto(image: UIImage) async throws -> AnalysisResult {
        guard !apiKey.isEmpty else {
            throw NSError(domain: "LLMVisionService", code: 401, userInfo: [NSLocalizedDescriptionKey: "Claude API Key not found. Please set CLAUDE_API_KEY in environment or secrets."])
        }
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw NSError(domain: "LLMVisionService", code: 400, userInfo: [NSLocalizedDescriptionKey: "Failed to process image data."])
        }
        
        let base64Image = imageData.base64EncodedString()
        
        let prompt = """
        Analyze this floor photo for a professional coating job estimate. 
        Identify the surface condition from these options: Clean, Stained, Coated, Cracked.
        Also describe any room shape details, obstacles, or accessibility issues visible.
        Provide your response in JSON format with the following keys:
        - surfaceCondition: (one of: Clean, Stained, Coated, Cracked)
        - notes: (detailed description of observations)
        - recommendations: (suggested next steps like moisture test or specific prep)
        - confidenceScore: (A value between 0.0 and 1.0 representing your certainty about the surface condition and defects)
        """
        
        let payload: [String: Any] = [
            "model": "claude-3-5-sonnet-20240620",
            "max_tokens": 1024,
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "image",
                            "source": [
                                "type": "base64",
                                "media_type": "image/jpeg",
                                "data": base64Image
                            ]
                        ],
                        [
                            "type": "text",
                            "text": prompt
                        ]
                    ]
                ]
            ]
        ]
        
        var request = URLRequest(url: apiURL)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.addValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            let errorMsg = String(data: data, encoding: .utf8) ?? "Unknown API Error"
            throw NSError(domain: "LLMVisionService", code: 500, userInfo: [NSLocalizedDescriptionKey: "API Error: \(errorMsg)"])
        }
        
        let anthropicResponse = try JSONDecoder().decode(AnthropicResponse.self, from: data)
        guard let textContent = anthropicResponse.content.first(where: { $0.type == "text" })?.text else {
            throw NSError(domain: "LLMVisionService", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to extract text from API response."])
        }
        
        let cleanJSON = extractJSON(from: textContent)
        return try JSONDecoder().decode(AnalysisResult.self, from: Data(cleanJSON.utf8))
    }
    
    private func extractJSON(from text: String) -> String {
        if let rangeStart = text.range(of: "{"), let rangeEnd = text.range(of: "}", options: .backwards) {
            return String(text[rangeStart.lowerBound...rangeEnd.upperBound])
        }
        return text
    }
}

// Helper models for Anthropic API
struct AnthropicResponse: Codable {
    let content: [AnthropicContent]
}

struct AnthropicContent: Codable {
    let type: String
    let text: String?
}

// Small helper if URLSessionRequest is not a thing (it should be URLRequest)
private typealias URLSessionRequest = URLRequest
