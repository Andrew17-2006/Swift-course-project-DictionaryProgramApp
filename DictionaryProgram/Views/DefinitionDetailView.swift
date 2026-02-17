import SwiftUI
import UIKit

struct DefinitionDetailView: View {
    let definition: Definition
    @State private var isCopied: Bool = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                definitionSection
                
                if let example = definition.example, !example.isEmpty {
                    exampleSection(example)
                }
                
                metaInfoSection
                actionButtons
            }
            .padding()
        }
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.05), Color.purple.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(definition.word)
                    .font(.headline)
                    .fontWeight(.bold)
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "book.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Spacer()
            }
            
            Text(definition.word)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
        )
    }
    
    private var definitionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "text.alignleft")
                    .foregroundColor(.blue)
                Text("Визначення")
                    .font(.headline)
                    .fontWeight(.bold)
            }
            
            Text(definition.definition)
                .font(.body)
                .foregroundColor(.primary)
                .lineSpacing(4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
    
    private func exampleSection(_ example: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.orange)
                Text("Приклад використання")
                    .font(.headline)
                    .fontWeight(.bold)
            }
            
            Text(example)
                .font(.body)
                .italic()
                .foregroundColor(.secondary)
                .lineSpacing(4)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.orange.opacity(0.1))
                )
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
    
    private var metaInfoSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 20) {
                StatBadge(
                    icon: "hand.thumbsup.fill",
                    value: "\(definition.thumbsUp)",
                    color: .green
                )
                
                StatBadge(
                    icon: "hand.thumbsdown.fill",
                    value: "\(definition.thumbsDown)",
                    color: .red
                )
                
                Spacer()
            }
            
            if !definition.author.isEmpty {
                HStack {
                    Image(systemName: "person.circle.fill")
                        .foregroundColor(.blue)
                    Text("Автор:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(definition.author)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    Spacer()
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue.opacity(0.1))
                )
            }
        }
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                copyToClipboard()
            } label: {
                HStack {
                    Image(systemName: isCopied ? "checkmark.circle.fill" : "doc.on.doc.fill")
                    Text(isCopied ? "Скопійовано!" : "Копіювати визначення")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: isCopied ? [.green, .green] : [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .animation(.easeInOut(duration: 0.3), value: isCopied)
        }
        .padding(.top, 8)
    }
    
    private func copyToClipboard() {
        let textToCopy = """
        Термін: \(definition.word)
        
        Визначення: \(definition.definition)
        \(definition.example.map { "\nПриклад: \($0)" } ?? "")
        """
        
        UIPasteboard.general.string = textToCopy
        
        withAnimation {
            isCopied = true
        }
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                isCopied = false
            }
        }
    }
}

struct StatBadge: View {
    let icon: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
        }
        .foregroundColor(color)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.15))
        )
    }
}
