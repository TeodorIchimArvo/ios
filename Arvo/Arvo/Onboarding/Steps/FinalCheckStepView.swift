//
//  FinalCheckStepView.swift
//  Arvo
//
//  Created by Konrad on 02.11.2025.
//

import SwiftUI
import PDFKit
import DesignSystem

struct FinalCheckStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var checkLegalName: Bool = false
    @State private var checkFullAddress: Bool = false
    @State private var checkIssueDate: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            // PDF viewer placeholder
            PDFViewerPlaceholder()
                .frame(height: 400)
                .cornerRadius(8)
            
            // Checkboxes
            VStack(spacing: 12) {
                checkboxRow(
                    isChecked: $checkLegalName,
                    text: "Full legal name  is clear and visible"
                )
                
                checkboxRow(
                    isChecked: $checkFullAddress,
                    text: "Full address is clear and visible"
                )
                
                checkboxRow(
                    isChecked: $checkIssueDate,
                    text: "Document is issued in the last 3 months (Not required for title deeds)"
                )
            }
            
            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
    }
    
    private func checkboxRow(isChecked: Binding<Bool>, text: String) -> some View {
        Button(action: {
            isChecked.wrappedValue.toggle()
        }) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isChecked.wrappedValue ? "checkmark.square.fill" : "square")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundColor(isChecked.wrappedValue ? .green : .gray)
                
                Text(text)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

// MARK: - PDF Viewer Placeholder
struct PDFViewerPlaceholder: View {
    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color.gray.opacity(0.1))
            
            VStack(spacing: 16) {
                // Simulated PDF toolbar
                HStack {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("1 / 2")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    HStack(spacing: 16) {
                        Image(systemName: "minus")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        Text("100%")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                        
                        Image(systemName: "plus")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.black.opacity(0.8))
                .frame(maxWidth: .infinity)
                
                Spacer()
                
                // Simulated document content
                VStack(spacing: 8) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 20)
                        .frame(maxWidth: .infinity)
                    
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 20)
                        .frame(maxWidth: .infinity)
                    
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 20)
                        .frame(maxWidth: 200, alignment: .leading)
                }
                .padding(.horizontal, 40)
                
                Spacer()
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - PDF Viewer (Real Implementation)
struct PDFViewer: UIViewRepresentable {
    let pdfDocument: PDFDocument?
    
    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePage
        pdfView.displayDirection = .vertical
        pdfView.document = pdfDocument
        return pdfView
    }
    
    func updateUIView(_ uiView: PDFView, context: Context) {
        uiView.document = pdfDocument
    }
}

