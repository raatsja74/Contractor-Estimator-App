import UIKit
import SwiftUI

class PDFExportService {
    
    static func generatePDF(for job: Job) -> Data? {
        guard let estimate = job.estimate else { return nil }
        
        let pageWidth: CGFloat = 612  // US Letter
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 50
        
        let pdfMetaData = [
            kCGPDFContextCreator: "FloorQuote",
            kCGPDFContextAuthor: "Award Coatings",
            kCGPDFContextTitle: "Estimate for \(job.name)"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            var yPosition: CGFloat = margin
            
            // --- Header ---
            let headerFont = UIFont.systemFont(ofSize: 28, weight: .bold)
            let headerAttributes: [NSAttributedString.Key: Any] = [
                .font: headerFont,
                .foregroundColor: UIColor.black
            ]
            let headerText = "Floor Coating Estimate"
            headerText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: headerAttributes)
            yPosition += 40
            
            // --- Subheader (Job Name) ---
            let subheaderFont = UIFont.systemFont(ofSize: 18, weight: .semibold)
            let subheaderAttributes: [NSAttributedString.Key: Any] = [
                .font: subheaderFont,
                .foregroundColor: UIColor.darkGray
            ]
            job.name.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: subheaderAttributes)
            yPosition += 30
            
            // --- Job Info ---
            let bodyFont = UIFont.systemFont(ofSize: 14, weight: .regular)
            let labelFont = UIFont.systemFont(ofSize: 12, weight: .medium)
            let labelColor = UIColor.gray
            
            func drawRow(label: String, value: String) {
                label.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: labelFont, .foregroundColor: labelColor])
                value.draw(at: CGPoint(x: margin + 150, y: yPosition), withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black])
                yPosition += 24
            }
            
            yPosition += 10
            drawRow(label: "Address:", value: job.address)
            drawRow(label: "Date:", value: job.createdAt.formatted(date: .abbreviated, time: .omitted))
            drawRow(label: "Status:", value: job.status.rawValue)
            
            // --- Divider ---
            yPosition += 10
            let dividerPath = UIBezierPath()
            dividerPath.move(to: CGPoint(x: margin, y: yPosition))
            dividerPath.addLine(to: CGPoint(x: pageWidth - margin, y: yPosition))
            UIColor.lightGray.setStroke()
            dividerPath.stroke()
            yPosition += 20
            
            // --- Estimate Breakdown ---
            let sectionTitleFont = UIFont.systemFont(ofSize: 16, weight: .bold)
            "ESTIMATE BREAKDOWN".draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: sectionTitleFont, .foregroundColor: UIColor.black])
            yPosition += 30
            
            drawRow(label: "Square Feet:", value: String(format: "%.0f sq ft", estimate.sqft))
            drawRow(label: "Surface Condition:", value: estimate.surfaceCondition.rawValue)
            drawRow(label: "Coating Type:", value: estimate.coatingType.rawValue)
            drawRow(label: "Number of Coats:", value: "\(estimate.coats)")
            drawRow(label: "Cove Base:", value: estimate.coveBase ? "Yes" : "No")
            
            // --- Notes ---
            if !estimate.notes.isEmpty {
                yPosition += 20
                "NOTES".draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: sectionTitleFont, .foregroundColor: UIColor.black])
                yPosition += 25
                
                let notesRect = CGRect(x: margin, y: yPosition, width: pageWidth - (margin * 2), height: 100)
                let notesAttributes: [NSAttributedString.Key: Any] = [
                    .font: bodyFont,
                    .foregroundColor: UIColor.darkGray
                ]
                let attributedNotes = NSAttributedString(string: estimate.notes, attributes: notesAttributes)
                attributedNotes.draw(in: notesRect)
                yPosition += 110
            }
            
            // --- Total Price (Hero) ---
            yPosition += 30
            let priceBoxRect = CGRect(x: margin, y: yPosition, width: pageWidth - (margin * 2), height: 80)
            let priceBoxPath = UIBezierPath(roundedRect: priceBoxRect, cornerRadius: 12)
            UIColor(red: 0.19, green: 0.82, blue: 0.35, alpha: 0.1).setFill()
            priceBoxPath.fill()
            UIColor(red: 0.19, green: 0.82, blue: 0.35, alpha: 0.5).setStroke()
            priceBoxPath.stroke()
            
            let priceFont = UIFont.monospacedDigitSystemFont(ofSize: 36, weight: .bold)
            let priceAttributes: [NSAttributedString.Key: Any] = [
                .font: priceFont,
                .foregroundColor: UIColor(red: 0.19, green: 0.82, blue: 0.35, alpha: 1.0)
            ]
            let priceString = String(format: "$%.2f", estimate.calculatedPrice)
            let priceSize = priceString.size(withAttributes: priceAttributes)
            let priceX = priceBoxRect.midX - (priceSize.width / 2)
            let priceY = priceBoxRect.midY - (priceSize.height / 2)
            priceString.draw(at: CGPoint(x: priceX, y: priceY), withAttributes: priceAttributes)
            
            // --- Footer ---
            let footerY = pageHeight - margin - 20
            let footerFont = UIFont.systemFont(ofSize: 10, weight: .regular)
            let footerAttributes: [NSAttributedString.Key: Any] = [
                .font: footerFont,
                .foregroundColor: UIColor.gray
            ]
            let footerText = "Generated by FloorQuote • \(Date().formatted(date: .abbreviated, time: .shortened))"
            footerText.draw(at: CGPoint(x: margin, y: footerY), withAttributes: footerAttributes)
        }
        
        return data
    }
}
