import SwiftUI

struct CalculatorPanelView: View {
    @ObservedObject var viewModel: CalculatorViewModel
    var onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Input field
            TextField("Type to calculate...", text: $viewModel.inputText)
                .textFieldStyle(.plain)
                .font(.system(size: 24, weight: .light, design: .default))
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .onSubmit {
                    viewModel.copyResult()
                    onDismiss()
                }

            // Result display
            HStack {
                Spacer()

                if viewModel.copied {
                    Text("Copied!")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.green)
                        .transition(.opacity)
                } else if let result = viewModel.result {
                    Text("= \(result.displayString)")
                        .font(.system(size: 18, weight: .regular, design: .monospaced))
                        .foregroundColor(.secondary)
                        .contentTransition(.numericText())
                        .onTapGesture {
                            viewModel.copyResult()
                        }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
            .padding(.top, 4)
            .frame(height: 32)
            .animation(.easeInOut(duration: 0.15), value: viewModel.result?.displayString)
            .animation(.easeInOut(duration: 0.15), value: viewModel.copied)
        }
        .frame(width: 600, height: 80)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primary.opacity(0.1), lineWidth: 1)
        )
        .onExitCommand {
            onDismiss()
        }
    }
}
