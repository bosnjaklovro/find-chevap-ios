import SwiftUI

struct FlowLayout<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let data: Data
    let content: (Data.Element) -> Content

    init(tags: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = tags
        self.content = content
    }

    var body: some View {
        let rows = computeRows()

        return VStack(alignment: .leading, spacing: 8) {
            ForEach(0..<rows.count, id: \.self) { rowIndex in
                HStack(spacing: 8) {
                    ForEach(rows[rowIndex], id: \.self) { item in
                        content(item)
                    }
                }
            }
        }
    }

    private func computeRows() -> [[Data.Element]] {
        var rows: [[Data.Element]] = [[]]
        var currentRowWidth: CGFloat = 0
        let maxWidth = UIScreen.main.bounds.width - 40

        for item in data {
            let itemWidth = (String(describing: item).count * 8) + 40

            if currentRowWidth + CGFloat(itemWidth) > maxWidth {
                rows.append([item])
                currentRowWidth = CGFloat(itemWidth)
            } else {
                rows[rows.count - 1].append(item)
                currentRowWidth += CGFloat(itemWidth)
            }
        }

        return rows
    }
}
