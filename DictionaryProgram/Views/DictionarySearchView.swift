import SwiftUI
import Combine

struct DictionarySearchView: View {
    @StateObject private var viewModel = DictionaryViewModel()
    @FocusState private var isSearchFocused: Bool
    @State private var showClearHistoryAlert = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.05), Color.purple.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                searchSection
                
                if viewModel.isLoading {
                    loadingView
                } else if let error = viewModel.errorMessage {
                    errorView(error)
                } else if viewModel.noResults {
                    noResultsView
                } else if viewModel.definitions.isEmpty && viewModel.searchQuery.isEmpty {
                    emptyStateView
                } else {
                    definitionsList
                }
            }
        }
        .navigationTitle("Словник програміста")
        .navigationBarTitleDisplayMode(.large)
        .alert("Очистити історію?", isPresented: $showClearHistoryAlert) {
            Button("Скасувати", role: .cancel) {}
            Button("Очистити", role: .destructive) {
                viewModel.searchHistory.removeAll()
            }
        }
    }
    
    private var searchSection: some View {
        VStack(spacing: 12) {
            searchField
            
            if !viewModel.searchHistory.isEmpty {
                historySection
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
    
    private var searchField: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 16, weight: .medium))
                
                TextField("Введіть термін...", text: $viewModel.searchQuery)
                    .textFieldStyle(.plain)
                    .focused($isSearchFocused)
                    .onSubmit {
                        Task { await viewModel.search() }
                    }
                
                if !viewModel.searchQuery.isEmpty {
                    Button {
                        viewModel.searchQuery = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSearchFocused ? Color.blue : Color.clear, lineWidth: 2)
            )
            
            Button {
                Task {
                    await viewModel.search()
                    isSearchFocused = false
                }
            } label: {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 28))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(
                        viewModel.searchQuery.isEmpty ? Color.secondary : Color.blue,
                        viewModel.searchQuery.isEmpty ? Color.clear : Color.purple.opacity(0.3)
                    )
            }
            .disabled(viewModel.searchQuery.isEmpty)
        }
    }
    
    private var historySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Історія пошуку")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button {
                    showClearHistoryAlert = true
                } label: {
                    Text("Очистити")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.searchHistory, id: \.self) { term in
                        Button {
                            viewModel.selectFromHistory(term: term)
                            isSearchFocused = false
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "clock.arrow.circlepath")
                                    .font(.caption)
                                Text(term)
                                    .fontWeight(.medium)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Color.blue.opacity(0.1))
                            )
                            .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("Завантаження...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Помилка")
                .font(.title2)
                .fontWeight(.bold)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button {
                Task { await viewModel.search() }
            } label: {
                Text("Спробувати ще раз")
                    .fontWeight(.semibold)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var noResultsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 50))
                .foregroundColor(.secondary)
            
            Text("Нічого не знайдено")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("За запитом '\(viewModel.searchQuery)' результатів немає.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "book.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
            }
            
            Text("Ласкаво просимо!")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Почніть вводити технічний термін у пошуковому полі, щоб знайти його визначення та приклади використання.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var definitionsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.definitions) { definition in
                    NavigationLink {
                        DefinitionDetailView(definition: definition)
                    } label: {
                        DefinitionRowView(definition: definition)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .scrollDismissesKeyboard(.immediately)
    }
}
