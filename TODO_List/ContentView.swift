import SwiftUI

struct ContentView: View {

    // Datos (se cargan desde UserDefaults al iniciar)
    @State private var tasks: [TaskItem] = []

    // Inputs
    @State private var newTitle: String = ""
    @State private var newDetails: String = ""
    @State private var newEmoji: String = "📝"

    @FocusState private var focusedField: Field?
    enum Field { case title, details, emoji }

    // Persistencia
    private let storageKey = "saved_tasks"

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {

                // Formulario de alta
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        TextField("Emoji", text: $newEmoji)
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)
                            .frame(width: 80)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .focused($focusedField, equals: .emoji)

                        TextField("Título de la tarea…", text: $newTitle)
                            .textInputAutocapitalization(.sentences)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .focused($focusedField, equals: .title)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .details }
                    }

                    TextField("Descripción (opcional)…", text: $newDetails, axis: .vertical)
                        .lineLimit(2...4)
                        .textInputAutocapitalization(.sentences)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .focused($focusedField, equals: .details)
                        .submitLabel(.done)
                        .onSubmit { addTask() }

                    Button {
                        addTask()
                    } label: {
                        Label("Agregar", systemImage: "plus.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(newTitleTrimmed.isEmpty)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                // Lista
                List {
                    if tasks.isEmpty {
                        ContentUnavailableView(
                            "Sin tareas",
                            systemImage: "checklist",
                            description: Text("Agrega una tarea con título, descripción y emoji.")
                        )
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(tasks) { task in
                            TaskRow(task: task) {
                                toggleDone(task)
                            }
                        }
                        .onDelete(perform: delete)
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Mis tareas")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { EditButton() }
                ToolbarItem(placement: .keyboard) {
                    HStack {
                        Spacer()
                        Button("Listo") { focusedField = nil }
                    }
                }
            }
        }
        // Cargar al iniciar
        .onAppear {
            loadTasks()

            // Si no hay nada guardado, deja unos ejemplos (opcional)
            if tasks.isEmpty {
                tasks = [
                    TaskItem(title: "Estudiar SwiftUI", details: "Repasar List y @State", emoji: "📚"),
                    TaskItem(title: "Entregar evidencia", details: "Subir tarea a la plataforma", emoji: "✅", isDone: true)
                ]
                saveTasks()
            }
        }
        // Guardar cada vez que cambie el arreglo
        .onChange(of: tasks) { _ in
            saveTasks()
        }
    }

    // MARK: - Helpers
    private var newTitleTrimmed: String {
        newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Acciones
    private func addTask() {
        let title = newTitleTrimmed
        guard !title.isEmpty else { return }

        let emoji = newEmoji.trimmingCharacters(in: .whitespacesAndNewlines)
        let details = newDetails.trimmingCharacters(in: .whitespacesAndNewlines)

        withAnimation(.spring) {
            tasks.insert(
                TaskItem(
                    title: title,
                    details: details,
                    emoji: emoji.isEmpty ? "📝" : emoji,
                    createdAt: .now,
                    isDone: false
                ),
                at: 0
            )
        }

        newTitle = ""
        newDetails = ""
        newEmoji = "📝"
        focusedField = nil
    }

    private func delete(at offsets: IndexSet) {
        withAnimation {
            tasks.remove(atOffsets: offsets)
        }
    }

    private func toggleDone(_ task: TaskItem) {
        guard let idx = tasks.firstIndex(of: task) else { return }
        withAnimation(.easeInOut) {
            tasks[idx].isDone.toggle()
        }
    }

    // MARK: - Persistencia (UserDefaults)
    private func saveTasks() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadTasks() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([TaskItem].self, from: data) else {
            return
        }
        tasks = decoded
    }
}

// MARK: - Row
struct TaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void

    private static let df: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_MX")
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: 12) {

                ZStack(alignment: .bottomTrailing) {
                    Text(task.emoji)
                        .font(.system(size: 28))

                    Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(task.title)
                            .font(.headline)
                            .foregroundStyle(task.isDone ? .secondary : .primary)
                            .strikethrough(task.isDone, color: .secondary)

                        Spacer()

                        Text(Self.df.string(from: task.createdAt))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if !task.details.isEmpty {
                        Text(task.details)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}


/*
CÓMO USAR LA APLICACIÓN (To-Do List)

1) Agregar una tarea:
   - Escribe un emoji (opcional) en el campo “Emoji”.
   - Escribe el título en “Título de la tarea…”.
   - Agrega una descripción (opcional).
   - Presiona “Agregar” o el botón “done” del teclado.

2) Marcar como completada:
   - Toca la tarea en la lista para alternar entre completada / pendiente.

3) Eliminar una tarea:
   - Desliza la tarea hacia la izquierda para borrar (swipe delete),
     o usa el botón “Edit” en la parte superior para borrar varias.

4) Ver fecha:
   - Cada tarea guarda la fecha/hora en la que fue creada y se muestra en la fila.
*/
