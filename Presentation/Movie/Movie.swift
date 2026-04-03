import SwiftUI
import Kingfisher
import UIKit

struct MovieView : View {
    @ObservedObject var viewModel: MovieViewModel
    @State private var showCollectionsDialog = false
    @State private var showReviewDialog = false
    @State private var draftText: String = ""
    @State private var draftRating: Int = 0
    @State private var draftAnonymous: Bool = false
    @State private var editingReviewId: UUID? = nil
    
    private var movie: MovieDetailsUIModel {
        viewModel.movie ?? viewModel.exampleMovie
    }
    @Environment(\.dismiss) private var dismiss
    
    private var accent: Color { Color("Accent") }
    private var background: Color { Color("Background") }
    private var gray: Color { Color("Gray") }
    private var white: Color { Color("White") }
    private var darkGray: Color { Color("DarkGray") }

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    header
                    descriptionSection
                    addToCollectionButton
                    aboutSection
                    genresSection
                    reviewsSection
                }
                .padding(.bottom, 24)
            }
            .coordinateSpace(name: "scroll")
            
        }
        .background(background)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationBarBackButtonHidden(true)
        .ignoresSafeArea()
        .sheet(isPresented: $showReviewDialog) {
            ReviewDialog(
                accent: accent,
                background: darkGray,
                white: white,
                gray: gray,
                text: $draftText,
                rating: $draftRating,
                isAnonymous: $draftAnonymous,
                onSave: {
                    let text = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !text.isEmpty, draftRating > 0 else { return }
                    if let reviewId = editingReviewId {
                        viewModel.editReview(id: reviewId, text: text, rating: draftRating, isAnonymous: draftAnonymous) {
                            draftText = ""
                            draftRating = 0
                            draftAnonymous = false
                            editingReviewId = nil
                            showReviewDialog = false
                        }
                    } else {
                        viewModel.addReview(text: text, rating: draftRating, isAnonymous: draftAnonymous) {
                            draftText = ""
                            draftRating = 0
                            draftAnonymous = false
                            editingReviewId = nil
                            showReviewDialog = false
                        }
                    }
                },
                onCancel: {
                    showReviewDialog = false
                    editingReviewId = nil
                }
            )
            .presentationDetents([.height(420)])
            .presentationDragIndicator(.hidden)
        }
        .confirmationDialog(
            "Добавить в коллекцию",
            isPresented: $showCollectionsDialog,
            titleVisibility: .visible
        ) {
            ForEach(viewModel.collections) { collection in
                Button(collection.name) {
                    viewModel.addCurrentMovie(to: collection.id)
                }
            }
        }
    }
}


private extension MovieView {
    var header: some View {
        ZStack(alignment: .bottomLeading) {
            KFImage(URL(string: movie.poster))
                .placeholder { Color.black.opacity(0.2) }
                .resizable()
                .scaledToFill()
                .frame(height: 250)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [Color.black.opacity(0.0), Color.black.opacity(0.75)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .ignoresSafeArea(edges: .top)
        
            
            VStack(alignment: .leading) {
                
                Text(movie.name)
                    .font(.ibmPlexSansBold(size: 36))
                    .foregroundColor(white)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
            
            HStack {
                Button(action: {
                    /* navback */
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(white)

                }
                Spacer()
                Button(action: { viewModel.changeFavoriteState() }) {
                    Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(accent)
                        .font(.ibmPlexSansSemiBold(size: 20))
                }
                .disabled(viewModel.isFavoriteUpdating)
            }
            .padding(.horizontal, 16)
            .padding(.top, 55)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}


private extension MovieView {
    var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(movie.description)
                .font(.ibmPlexSans(size: 14))
                .foregroundColor(white)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.clear)
        .cornerRadius(8)
        .padding(.horizontal, 16)
    }

    var addToCollectionButton: some View {
        Button(action: {
            viewModel.reloadCollections()
            showCollectionsDialog = true
        }) {
            Text("Добавить в коллекцию")
                .font(.ibmPlexSansSemiBold(size: 16))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(accent)
                .cornerRadius(8)
        }
        .padding(.horizontal, 16)
    }
}


private extension MovieView {
    var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("О фильме")
                .font(.ibmPlexSansBold(size: 22))
                .foregroundColor(.white)

            VStack(spacing: 4) {
                infoRow(title: "Год", value: String(movie.year))
                infoRow(title: "Страна", value: movie.country)
                infoRow(title: "Время", value: "\(movie.time) мин.")
                infoRow(title: "Слоган", value: movie.tagline)
                infoRow(title: "Режиссёр", value: movie.director)
                infoRow(title: "Бюджет", value: money(movie.budget))
                infoRow(title: "Сборы в мире", value: money(movie.fees))
                infoRow(title: "Возраст", value: "\(movie.ageLimit)+")
            }
            .background(background)
            .cornerRadius(8)
        }
        .padding(.horizontal, 16)
    }

    func infoRow(title: String, value: String) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .foregroundColor(gray)
                .frame(width: 90, alignment: .leading)
                .font(.ibmPlexSans(size: 14))
            Text(value)
                .foregroundColor(white)
                .font(.ibmPlexSans(size: 14))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    func money(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "$0"
    }
}


private extension MovieView {
    var genresSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Жанры")
                .font(.ibmPlexSansBold(size: 22))
                .foregroundColor(.white)

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 100), spacing: 8)],
                alignment: .leading,
                spacing: 8
            ) {
                ForEach(movie.genres, id: \.id) { genre in
                    Text(genre.name)
                        .font(.ibmPlexSansMedium(size: 14))
                        .foregroundColor(.white)
                        .frame(height: 27)
                        .padding(.horizontal, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(accent)
                        )
                }
            }
        }
        .padding(.horizontal, 16)
    }
}


private extension MovieView {
    var reviewsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Отзывы")
                    .font(.ibmPlexSansBold(size: 22))
                    .foregroundColor(.white)
                Spacer()
                Button(action: { ensureAuthOrPrompt() }) {
                    Image(systemName: "plus")
                        .foregroundColor(accent)
                        .font(.ibmPlexSansBold(size: 20))
                }
            }

            VStack(spacing: 12) {
                ForEach(movie.reviews.sorted { $0.createDateTime > $1.createDateTime }, id: \.id) { review in
                    reviewCell(review)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    func reviewCell(_ review: ReviewUIModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                KFImage(URL(string: review.author.avatar))
                    .placeholder { Circle().fill(Color.white.opacity(0.2)) }
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(review.isAnonymous ? "Анонимный пользователь" : review.author.nickName)
                        .foregroundColor(white)
                        .font(.ibmPlexSansMedium(size: 16))
                    if let uid = viewModel.currentUserId, uid == review.author.userId {
                        Text("мой отзыв")
                            .foregroundColor(gray)
                            .font(.ibmPlexSansMedium(size: 12))
                    }
                }

                Spacer()

                Text("\(review.rating)")
                    .frame(width: 21, height: 14)
                    .font(.ibmPlexSansMedium(size: 16))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 32).fill(ratingColor(for: review.rating)))
            }

            Text(review.reviewText)
                .foregroundColor(white)
                .font(.ibmPlexSans(size: 14))
                .multilineTextAlignment(.leading)

            Text(dateString(review.createDateTime))
                .foregroundColor(gray)
                .font(.ibmPlexSans(size: 12))

            if let uid = viewModel.currentUserId, uid == review.author.userId {
                HStack(spacing: 16) {
                    Spacer()
                    Button(action: {
                        draftText = review.reviewText
                        draftRating = review.rating
                        draftAnonymous = review.isAnonymous
                        editingReviewId = review.id
                        showReviewDialog = true
                    }) {
                        Image(systemName: "pencil")
                            .foregroundColor(white)
                            .font(.ibmPlexSansBold(size: 18))
                    }

                    Button(action: {
                        viewModel.deleteReview(id: review.id)
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color.red)
                            .font(.ibmPlexSansBold(size: 20))
                    }
                }
            }
        }
        .padding(12)
        .background(.clear)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(gray, lineWidth: 2)
        )
        
    }

    func dateString(_ date: Date) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "ru_RU")
        df.dateStyle = .short
        return df.string(from: date)
    }

    func ensureAuthOrPrompt() {
        if !viewModel.isAuthorized() {
            presentSignIn()
        } else {
            showReviewDialog = true
        }
    }

    func presentSignIn() {
        let signIn = SignInViewController()
        let nav = UINavigationController(rootViewController: signIn)
        nav.modalPresentationStyle = .fullScreen

        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = scene.windows.first,
           let host = window.rootViewController {
            host.present(nav, animated: true)
        }
    }
}

private struct ReviewDialog: View {
    let accent: Color
    let background: Color
    let white: Color
    let gray: Color
    @Binding var text: String
    @Binding var rating: Int
    @Binding var isAnonymous: Bool
    var onSave: () -> Void
    var onCancel: () -> Void

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Оставить отзыв")
                    .font(.ibmPlexSansBold(size: 24))
                    .foregroundColor(white)
                stars
                TextEditor(text: $text)
                    .frame(height: 140)
                    .scrollContentBackground(.hidden)
                    .background(RoundedRectangle(cornerRadius: 8).stroke(gray, lineWidth: 2))
                    .foregroundColor(white)
                    .overlay(
                        Group {
                            if text.isEmpty {
                                Text("Отзыв")
                                    .foregroundColor(gray)
                                    .padding(.leading, 8)
                                    .padding(.top, 12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    )

                HStack {
                    Text("Анонимный отзыв")
                        .foregroundColor(white)
                        .font(.ibmPlexSans(size: 16))
                    Spacer()
                    Toggle("", isOn: $isAnonymous)
                        .labelsHidden()
                }

                Button(action: onSave) {
                    Text("Сохранить")
                        .font(.ibmPlexSansSemiBold(size: 16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(accent)
                        .cornerRadius(4)
                }

                Button(action: onCancel) {
                    Text("Отмена")
                        .font(.ibmPlexSans(size: 16))
                        .foregroundColor(white)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(16)
        }
        .cornerRadius(16)
        .ignoresSafeArea(edges: .bottom)
    }

    private var stars: some View {
        HStack(spacing: 12) {
            ForEach(1...10, id: \.self) { idx in
                Image(systemName: idx <= rating ? "star.fill" : "star")
                    .foregroundColor(accent)
                    .font(.ibmPlexSans(size: 20))
                    .onTapGesture { rating = idx }
            }
        }
    }
}


func ratingColor(for rating: Int) -> Color {
    let clamped = max(0, min(rating, 10))
    let red = Double(10 - clamped) / 10.0
    let green = Double(clamped) / 10.0
    return Color(red: red, green: green, blue: 0)
}
