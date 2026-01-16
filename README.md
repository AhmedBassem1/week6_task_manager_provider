# Task Manager - Flutter Provider App

A modern, performant task management application built with Flutter, following **MVVM architecture** and using **Provider** for state management. This app demonstrates clean architecture principles, SOLID design patterns, and best practices for Flutter development.

## 📱 Features

- ✅ **Add, Edit, Delete Tasks** - Full CRUD operations
- ✅ **Toggle Task Completion** - Mark tasks as complete/incomplete
- ✅ **Task Descriptions** - Optional detailed descriptions
- ✅ **Persistent Storage** - Tasks saved locally using SharedPreferences
- ✅ **Smooth Animations** - Fade, slide, and scale animations throughout
- ✅ **Material 3 Design** - Modern UI with Material Design 3
- ✅ **Dark Mode Support** - Automatic theme switching
- ✅ **Form Validation** - Input validation for data integrity
- ✅ **Real-time Updates** - UI updates instantly via Provider
- ✅ **Performance Optimized** - ListView.builder, const widgets, efficient rebuilds

## 🏗️ Architecture

This app follows **MVVM (Model-View-ViewModel)** architecture with clean separation of concerns:

```
lib/
├── models/           # Data models (Task)
├── repositories/     # Data layer (TaskRepository)
├── viewmodels/       # Business logic (TaskViewModel)
├── screens/          # UI screens (View layer)
├── widgets/          # Reusable UI components
└── main.dart         # App entry point
```

### Architecture Layers

1. **Model Layer** (`models/`)
   - Pure data classes
   - JSON serialization/deserialization
   - Immutable data structures

2. **Repository Layer** (`repositories/`)
   - Abstracts data source
   - Handles persistence (SharedPreferences)
   - Implements `ITaskRepository` interface for testability

3. **ViewModel Layer** (`viewmodels/`)
   - Extends `ChangeNotifier` for Provider
   - Contains business logic
   - Manages app state
   - Notifies UI of changes

4. **View Layer** (`screens/`, `widgets/`)
   - Stateless widgets (where possible)
   - Uses `Consumer`/`Selector` for reactive updates
   - No business logic in UI

## 🔄 State Management with Provider

### What is Provider?

Provider is a popular Flutter state management solution that wraps `InheritedWidget` to make state management easier. It follows the **Observer pattern** and provides a clean way to share state across the widget tree.

### Why Provider?

- ✅ **Simple & Lightweight** - Minimal boilerplate
- ✅ **Performance** - Efficient rebuilds with `Consumer` and `Selector`
- ✅ **Testable** - Easy to mock and test
- ✅ **Reactive** - Automatic UI updates when state changes
- ✅ **Official Recommendation** - Recommended by Flutter team

### How Provider Works in This App

#### 1. **Setup** (main.dart)

```dart
MultiProvider(
  providers: [
    Provider<ITaskRepository>(
      create: (_) => TaskRepository(),
    ),
    ChangeNotifierProvider<TaskViewModel>(
      create: (context) => TaskViewModel(
        context.read<ITaskRepository>(),
      ),
    ),
  ],
  child: MaterialApp(...),
)
```

#### 2. **ViewModel** (TaskViewModel)

```dart
class TaskViewModel extends ChangeNotifier {
  List<Task> _tasks = [];
  
  List<Task> get tasks => List.unmodifiable(_tasks);
  
  Future<void> addTask(...) async {
    // Business logic
    _tasks.add(newTask);
    notifyListeners(); // Notify UI to rebuild
  }
}
```

#### 3. **Consuming State** (UI)

```dart
// Option 1: Consumer (rebuilds when any state changes)
Consumer<TaskViewModel>(
  builder: (context, viewModel, child) {
    return Text('Tasks: ${viewModel.tasks.length}');
  },
)

// Option 2: context.watch() (rebuilds on changes)
final viewModel = context.watch<TaskViewModel>();

// Option 3: context.read() (no rebuild, for actions)
final viewModel = context.read<TaskViewModel>();
viewModel.addTask(...);
```

### State Management Flow

```
User Action (UI)
    ↓
context.read<TaskViewModel>().addTask()
    ↓
TaskViewModel.addTask() [Business Logic]
    ↓
TaskRepository.saveTask() [Data Persistence]
    ↓
TaskViewModel.notifyListeners()
    ↓
Consumer/context.watch() detects change
    ↓
UI Rebuilds Automatically
```

## 🎯 SOLID Principles

This app follows SOLID principles:

- **S**ingle Responsibility: Each class has one reason to change
  - `TaskViewModel`: Manages task state
  - `TaskRepository`: Handles data persistence
  - `TaskItem`: Renders a single task

- **O**pen/Closed: Open for extension, closed for modification
  - `ITaskRepository` interface allows different implementations

- **L**iskov Substitution: Subtypes are substitutable
  - Any `ITaskRepository` implementation can replace `TaskRepository`

- **I**nterface Segregation: Clients depend only on what they need
  - Clean interfaces with focused methods

- **D**ependency Inversion: Depend on abstractions
  - `TaskViewModel` depends on `ITaskRepository`, not concrete implementation

## ⚡ Performance Optimizations

### 1. **ListView.builder**
- Only builds visible items
- Efficient for large lists
- Lazy loading

### 2. **Const Widgets**
- Mark widgets as `const` where possible
- Reduces rebuilds
- Better performance

### 3. **Selective Rebuilds**
- Use `Consumer`/`Selector` instead of rebuilding entire tree
- `context.read()` for actions (no rebuild)
- `context.watch()` only where needed

### 4. **Efficient Notifications**
- `notifyListeners()` called only when state actually changes
- Avoids unnecessary rebuilds

### 5. **Widget Splitting**
- Small, focused widgets
- Easier to optimize
- Better tree structure

## 🎨 UI/UX Enhancements

### Animations

- **AnimatedSwitcher**: Smooth transitions for checkbox toggles
- **AnimatedDefaultTextStyle**: Text style changes (strike-through)
- **Dismissible**: Swipe-to-delete with slide animation
- **ScaleTransition**: Checkbox scale animation
- **Fade transitions**: Smooth appearance/disappearance

### Material 3

- Modern design system
- Dynamic color theming
- Rounded corners (12px radius)
- Elevated surfaces
- Consistent spacing

### User Experience

- Empty state with helpful message
- Loading indicators
- Error handling with retry
- Confirmation dialogs for destructive actions
- Snackbar feedback for user actions
- Form validation with clear error messages

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd task_manager_provider
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Build for Production

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

## 📂 Project Structure

```
lib/
├── models/
│   └── task.dart                 # Task data model
├── repositories/
│   └── task_repository.dart      # Data persistence layer
├── viewmodels/
│   └── task_view_model.dart      # Business logic & state management
├── screens/
│   ├── task_list_screen.dart     # Main task list screen
│   └── add_edit_task_screen.dart # Add/Edit task screen
├── widgets/
│   └── task_item.dart            # Reusable task item widget
└── main.dart                      # App entry point
```

## 🧪 Testing

### Run Tests

```bash
flutter test
```

### Test Coverage

- Unit tests for ViewModel
- Widget tests for UI components
- Integration tests for user flows

## 📸 Screenshots

### Task List Screen
- Shows all tasks with completion status
- Empty state when no tasks
- Loading and error states

### Add/Edit Task Screen
- Form with validation
- Title and description fields
- Save and cancel actions

### Task Item
- Checkbox for completion
- Title and description
- Delete button
- Swipe-to-delete gesture

*Note: Add actual screenshots here for better documentation*

## 🎥 Video Walkthrough (4-5 Minutes)

### Outline

#### 1. **Project Overview** (30 seconds)
- Introduction to the app
- Key features demonstration
- Architecture overview

#### 2. **App Architecture** (1 minute)
- MVVM pattern explanation
- Layer separation (Model, Repository, ViewModel, View)
- SOLID principles in action
- Code walkthrough of architecture

#### 3. **Provider State Management Flow** (1.5 minutes)
- Provider setup in main.dart
- TaskViewModel extending ChangeNotifier
- How `notifyListeners()` works
- Consumer vs context.read() vs context.watch()
- Live code demonstration of state flow
- Show how UI updates automatically

#### 4. **Live Demo** (1.5 minutes)
- Add a new task
- Edit an existing task
- Toggle task completion
- Delete a task (with confirmation)
- Show real-time UI updates
- Demonstrate animations

#### 5. **Performance & UI Improvements** (30 seconds)
- ListView.builder optimization
- Const widgets
- Animation demonstrations
- Material 3 design highlights
- Dark mode toggle

### Recording Tips

- Use screen recording software (OBS, QuickTime, etc.)
- Show code while explaining
- Demonstrate features live
- Highlight key code sections
- Use smooth transitions between sections

## 🔧 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1          # State management
  shared_preferences: ^2.2.2 # Local storage
  uuid: ^4.3.3               # Unique IDs (if needed)
```

## 📝 Code Quality

- ✅ No `setState` for business logic
- ✅ Stateless widgets where possible
- ✅ Proper error handling
- ✅ Input validation
- ✅ Clean code structure
- ✅ Comprehensive comments
- ✅ Type safety

## 🐛 Known Issues

None at the moment. Please report any issues you encounter.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is open source and available under the MIT License.

## 👨‍💻 Author

Built with ❤️ using Flutter and Provider

---

## 📚 Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Provider Package](https://pub.dev/packages/provider)
- [Material Design 3](https://m3.material.io/)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

---

**Happy Coding! 🚀**
