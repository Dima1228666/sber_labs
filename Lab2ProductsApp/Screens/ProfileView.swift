import PhotosUI
import SwiftUI

struct ProfileView: View {

    @ObservedObject var viewModel: ProfileViewModel
    @State private var selectedPhoto: PhotosPickerItem?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                avatarSection

                profileField(title: "Имя", text: $viewModel.firstName)
                profileField(title: "Фамилия", text: $viewModel.lastName)
                phoneField
                notesSection
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color(.systemBackground))
        .task(id: selectedPhoto) {
            guard let selectedPhoto else { return }
            if let data = try? await selectedPhoto.loadTransferable(type: Data.self) {
                viewModel.updatePhoto(from: data)
            }
        }
    }

    private var avatarSection: some View {
        VStack(spacing: 8) {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                VStack(spacing: 8) {
                    Group {
                        if let image = viewModel.avatarImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                        } else {
                            ZStack {
                                Color.gray.opacity(0.12)
                                Text(viewModel.avatarEmoji)
                                    .font(.system(size: 56))
                            }
                        }
                    }
                    .frame(width: 120, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.gray.opacity(0.4), lineWidth: 1.5)
                    )

                    Text("Выбрать фото")
                        .font(.subheadline)
                }
            }
            .buttonStyle(.plain)
            .foregroundColor(.blue)

            if viewModel.avatarImage != nil {
                Button("Удалить фото", role: .destructive) {
                    selectedPhoto = nil
                    viewModel.removePhoto()
                }
                .font(.caption)
            }
        }
    }

    private func profileField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)

            TextField(title, text: text)
                .padding(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                )
        }
    }

    private var phoneField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Номер телефона")
                .font(.subheadline)
                .foregroundColor(viewModel.isPhoneInvalid ? .red : .secondary)

            TextField("+7 (999) 123-45-67", text: $viewModel.phoneNumber)
                .keyboardType(.phonePad)
                .foregroundColor(viewModel.isPhoneInvalid ? .red : .primary)
                .padding(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(viewModel.isPhoneInvalid ? Color.red : Color.gray.opacity(0.4), lineWidth: 1)
                )

            if viewModel.isPhoneInvalid {
                Text("Введите корректный российский номер (+7 или 8)")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Заметки")
                .font(.subheadline)
                .foregroundColor(.secondary)

            TextEditor(text: $viewModel.notes)
                .frame(minHeight: 150)
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                )
        }
    }
}
