import SwiftUI

struct SearchView: View {
    @StateObject private var vm = SearchViewModel()
    @StateObject private var history = SearchHistoryStore()
    @FocusState private var focused: Bool
    let onMovieTap: (Movie) -> Void

    var body: some View {
        VStack(spacing: 0) {
            searchBar

            ScrollView {
                if !vm.hasQuery {
                    historySection
                } else if vm.isLoading {
                    loadingGrid
                } else if let err = vm.errorMsg {
                    errorView(err)
                } else if vm.results.isEmpty {
                    emptyView
                } else {
                    VStack(spacing: 12) {
                        MovieGrid(
                            movies: vm.results,
                            onTap: { m in
                                history.add(vm.keyword)
                                onMovieTap(m)
                            },
                            onLoadMore: { _ in Task { await vm.loadMore() } }
                        )
                        if vm.isLoadingMore {
                            ProgressView().tint(Theme.accent).padding(.vertical, 10)
                        }
                    }
                    .padding(.top, 12)
                }
            }
        }
        .background(Theme.bg.ignoresSafeArea())
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Theme.textDim)
                TextField("Tìm phim, diễn viên...", text: $vm.keyword)
                    .focused($focused)
                    .foregroundColor(Theme.text)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .onChange(of: vm.keyword) { newValue in
                        vm.onKeywordChange(newValue)
                    }
                    .onSubmit {
                        history.add(vm.keyword)
                    }
                if !vm.keyword.isEmpty {
                    Button {
                        vm.keyword = ""
                        vm.onKeywordChange("")
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Theme.textDim)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .background(Theme.surface2)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            if focused || vm.hasQuery {
                Button("Huỷ") {
                    vm.keyword = ""
                    vm.onKeywordChange("")
                    focused = false
                }
                .foregroundColor(Theme.accent)
                .font(.system(size: 14, weight: .medium))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            if history.terms.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 34))
                        .foregroundColor(Theme.textDim)
                    Text("Nhập từ khóa để tìm phim")
                        .foregroundColor(Theme.textDim)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 80)
            } else {
                HStack {
                    Text("Tìm kiếm gần đây")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Theme.text)
                    Spacer()
                    Button("Xoá tất cả") {
                        history.clear()
                    }
                    .font(.system(size: 13))
                    .foregroundColor(Theme.accent)
                }
                .padding(.horizontal, 16)

                VStack(spacing: 0) {
                    ForEach(history.terms, id: \.self) { term in
                        HStack(spacing: 12) {
                            Image(systemName: "clock.arrow.circlepath")
                                .foregroundColor(Theme.textDim)
                                .font(.system(size: 14))
                            Button {
                                Task {
                                    await vm.searchNow(term)
                                    focused = false
                                }
                            } label: {
                                Text(term)
                                    .foregroundColor(Theme.text)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(.plain)

                            Button {
                                history.remove(term)
                            } label: {
                                Image(systemName: "xmark")
                                    .foregroundColor(Theme.textDim)
                                    .font(.system(size: 12, weight: .semibold))
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        Divider().background(Theme.surface2)
                    }
                }
            }
        }
        .padding(.top, 8)
    }

    private var loadingGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)], spacing: 14) {
            ForEach(0..<12, id: \.self) { _ in MovieSkeletonCard() }
        }
        .padding(12)
    }

    private func errorView(_ msg: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 34)).foregroundColor(Theme.textDim)
            Text(msg).foregroundColor(Theme.textDim)
        }
        .padding(40)
    }

    private var emptyView: some View {
        VStack(spacing: 8) {
            Image(systemName: "questionmark.folder")
                .font(.system(size: 34)).foregroundColor(Theme.textDim)
            Text("Không có kết quả cho \"\(vm.keyword)\"")
                .foregroundColor(Theme.textDim)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}
