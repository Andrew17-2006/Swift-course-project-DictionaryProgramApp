import SwiftUI

struct DefinitionRowView: View {
    let definition: Definition
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(definition.word)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(definition.definition)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
            
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: "hand.thumbsup.fill")
                        .font(.caption)
                    Text("\(definition.thumbsUp)")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(.green)
                
                HStack(spacing: 4) {
                    Image(systemName: "hand.thumbsdown.fill")
                        .font(.caption)
                    Text("\(definition.thumbsDown)")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(.red)
                
                Spacer()
                
                if !definition.author.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "person.circle.fill")
                            .font(.caption)
                        Text(definition.author)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.blue)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
        )
    }
}
