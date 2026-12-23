# TASKS


### IOS-00001 The Composable Architecture
    * A: Add TCA package dependency
    
### IOS-00002 Dependency Injection with Factory
    * A: Container-Based Dependency Factory Package
    
### IOS-00003 Basic UI and Features
    * A: Create basic `DashboardFeature`
        - remove ContentView
        - create basic DashboardView
    * B: Add initial DashboardView layout with mock data
        - create basic GroupBoxView for Walk and Calendar container
    * C: HealthMetricContext
        - Created HealthMetricContext to represent health metrics
        - Added a Picker in DashboardView to allow the user to switch between health metrics.
        - handle state and action in `DashboardFeature`
    * D: HealthDataListFeature
        - create `HealthDataListFeature`
        - add navigation/path
    * E: AddMetricDataFeature
        - create `AddMetricDataFeature`
        - add destination
        - create UI
        - handle basic validation
        - present Alert

### IOS-00004 HealthKit
    * A: Signing & Capabilities
        - add healthKit
        - add privacy description
    * B: HealthKitManager
        - create `DefaultHealthKitManager`
        - create container for application dependencies.
    * C: HealthKitPermissionFeatures
        - create Feature and view
    * D: UserDefaults
        - create `UserDefaultsServiceManager`
        - add DashboardFeatureService
        
### IOS-00005 HealthData
    * A: Get mock HealthData
    * B: Fetch HealthKit data
        - fetch steps data
        - steps charts basic UI
    * C: Step Bar Chart customizations
        - add chartXAxis and chartYAxis customizations
        - add chartXSelection &  RuleMark for selected x data chart

### IOS-00006 PieChart
    * A: Swift Algorithms
    * B: Average steps count calculation
        - create extension for weekdayInt 
        - calculate average health data per weekday
    * C: PieChart basic UI
        - create basic UI
        - pie chart interactivity
        - calculate total steps form 28 days

### IOS-00007 Tree-based navigation TCA
    * A: Create AppScreen
        - add appScreen 
    * B: create `AppTabFeature`
    * C: create `ActivityFeature` and `WorkoutFeature`
        - folder reorganizations
        - create two empty feature for test purposes
    * D: Connect new features to `AppTabFeature`
    * E: Navigation `ActivityFeature`
        - create `ActivityDetailsFeature`
        - add destination
        
### IOS-00008 AppTabContent
    * A: Add AppTabContent to handle NavigationSplitView for adaptive layout support.
    
### IOS-00009 Weight Chart
    * A: Weight chart basic UI
        - added a switch in DashboardView to dynamically display content based on the selected health metric i
        - implemented updateWeightChartData to handle the retrieval of weight-related data and update the state to display the processed information in the chart
        - chart basic UI
        - change unit to kilo
    * B: WeightChart Interactivity
    
### IOS-00010 WidgetFeature
    * A: New independent Features for each Chart 
        - create empty chart widget feature
    * B: WeightGoalWidget chart & feature
        - extract all necessary code to WeightGoalWidgetFeature
        - refactor destination
    * C: StepPieWidget chart & feature
        - extract all necessary code to StepPieWidgetFeature
    * D: StepWidget chart & feature. Dashboard Feature and View refactor
        - extract all necessary code to StepWidgetFeature
        - refactor Dashboard feature and view
        - remove path form DashboardFeature
        - add struct and create mock data
        - add Preview to all charts
    * E: Optimized Data Loading in Widgets
        - Introduced a state flag (isFirstAppearance) to ensure data is loaded only on the initial appearance of the view.

### IOS-00011 Weight Bar Chart UI & Feature
    * A: WeightBarWidget
        - WeightBarFeature    
        - WeightDiffBarChart

### IOS-00012 HealthDataListFeature
    * A: Displaying correct data passed to the list
    * B: Write Step & Weight Data to HealthKit 
    * C: Save and reload data
        - Add delegate enum to handle events related to `AddMetricDataFeature`.

### IOS-00013 Integrate Scope in `DashboardFeature` and UI optimization
    * A: Add scope and refreshable
        - add Refreshable to DashboardFeature
        - refactor StepPieWidgetFeature
        - refactor StepWidgetFeature
        - refactor WeightDiffWidgetFeature
        - refactor WeightGoalWidgetFeature
    * B: ChartGroupBoxHeader View
        - create new view and cleanup the code
    * C: ChartContent
        - WeightGoalWidgetView+ChartContent
        - WeightDiffWidget+ChartContent
        - StepWidget+ChartContent
        - StepPieWidget+ChartContent
        
### IOS-00014 Personal Records 
    * A: PersonDataFeature (parent)
    * B: WeightAndGoal
        - Change to `Records` tab
        - WeightGoalFeature
        - CurrentWightFeature
        - SetWeightGoalFeature
        - Basic navigation in WeightAndGoal
    * C: CurrentWeight
        - Pass the date through the feature to handle time-specific data.
        - Implement a service to manage weight goals effectively.
        - Design and develop the user interface.
    * D: WeightGoalView
        - Design and develop the user interface.
    * E: Refactor UI
        - Created reusable components for improved modularity and code maintainability.
    * F: Open permission screen
        - open permission screen when no data available in current weight widget

### IOS-00015 SwiftDataManager
    * A: Create SwiftData manager and add CurrentWeightEntity
        - create SwiftDataManager
        - add to Factory
        - create first model
    * B: Create RecordsRepository
        - Added `RecordsRepository` to handle data persistence and operations related to SwiftData.
        - Organized and cleaned up folder structure to improve project maintainability.
    * C: Integrate Save Action and Fetch 
        - Connect Save Action in SetWeightGoalFeature:
        - Update WeightGoalFeature to Fetch Latest Data
    * D: WeightGoalWidgetFeature
        - Add functionality to display user’s weight goal on the chart after setting it
        
### IOS-00016 HealthPermission Bug
        - Fixed the bug where the HealthPermission sheet was not appearing (introduced during refactoring).
        - Added a ContentUnavailableView with a button to fetch mock data.
### IOS-00017 View State
    * A: Refactored state and action logic in DashboardFeature using ViewState
        - add view state to first view `Dashboard Feature`
        - differentiate behavior for simulator and physical device after HealthKit authorization
        
### IOS-00018 WeightLiftingStats
    * A: WeightLiftingStats Feature
        - create basic WeightLiftingStatsFeature
    * B: Create basic container for UI and Navigation
        - organized files into appropriate folders
        - create new basic WeightLiftingGoalsFeature
        - navigate to empty WeightLiftingGoalsFeature
    * C: WeightLifting widget body content  
        - generate mock data for display in the view. 
    * D: CleanUp
        - extract dummy data generation to mock module
        - create empty repo for WeightLifting 
        - clean up WeightLiftingStats feature
    * E: WeightLiftingGoalsContent
        - small UI improvements
        
### IOS-00019 WeightLifting flow
    * A: SetEditGoalFeature 
        - implemented `SetEditGoalFeature` to manage the goal-setting flow for weightlifting exercises.
        - designed and built the user interface for setting and editing weightlifting goals.
        - improve navigation flow for deeper feature exploration
        - added button for recording training results 
    * B: Navigation in WeightLiftingGoalsView
        - Working on the navigation flow from WeightLiftingGoalsView to ExerciseDetailsFeature.
        - Refining state handling and deep-linking between views.
        - improve navigation flow
    * C: Views Presentation
        - work in progress on view presentation format
        - refining the structure and content of views
        - using hardcoded values as placeholders for now
        - add `AddMeasurementFeature` and assigned its execution to a button
    * D: AddMeasurementFeature UI
        - Added state properties for specific movement types: weightlifting, strength, fitness, cross, hero
        - create and connect all picker in AddMeasurementFeature
        - clean up the files
        - early validation of input fields 
        
### IOS-00020 CoreData
    - CleanUp SwiftData
    * A: CoreDataManager
        - Refactored all weight goal-related logic, including setting, updating, and displaying the goal, by centralizing data handling in SetWeightGoalService, standardizing state management in WeightGoalFeature, and optimizing view updates for consistency and scalability
        - Test some staf with core data in WorkoutFeature
    * B: Combine and CoreData

### IOS-00021 Obsidian app - create flow diagram
    - project files organization
    - add new FeatureDiagram file

### IOS-00022 CoreData Diagram
    A: CoreData - new entity
        - Renamed `CurrentWeightEntity` add new property
        - created core data diagram file
    B: CoreData diagram file
    C: Test save data with fake user
    
### IOS-00023 CRUD Workout functionality
    A: Data Preparation & Save Implementation
        - Prepare data for repository and implement save functionality  
        - A unified interface (MovementType) has been introduced for exercises, ensuring consistency across different workout types.
    B: Implement CRUD for GoalWorkout & WorkoutsLog
        - Implemented saving functionality for all workout types using Core Data
        - Ensured `MovementType` consistency across different workout entities
        - Refactored repository logic for improved data integrity
        - Validated and handled user existence before workout logging
        - Established correct relationships between `WorkoutsLogEntity` and workout entities

### IOS-00024 Read WorkoutType Data 
    A: WorkoutWeightlifting - fetchWeightLiftingStats
        - create WorkoutWeightlifting
        - read WorkoutWeightliftingEntity and map 
    B: StrengthSummary
        - StrengthSummaryFeature
        - workoutStrengthRepository
        - Groupiewng strength workouts by movement type (groupWorkoutsByMovement).
        - Sorting within groups by movement name (sortGroupedWorkouts).
        - Determining the best result based on the highest value (findBestWorkout).
        - Creating summary objects (MovementSummary) based on the best results and goal (createMovementSummary).
    C: Strength Scores
        - folder reorganizations
        - create StrengthScoreFeature
        - grouped workout data and display in container views
    D: Strength Info
        - Created MovementInfoFeature, implementing a common WorkoutMovementType interface based on MovementType, allowing support for various types of workouts.
        - This abstraction ensures modularity and reusability across different parts of the application, making it easier to extend and integrate with different workout types.
    E: MovementDetailsFeature
        - create details chart
        
### IOS-00025 Refactor for a shared interface
    A: Shared interface for summary workout
        - SummaryFeature
        - ScoresFeature
        - MovementInfoFeature
        - MovementDetailsFeature
    B: CleanUp
        - Remove StrengthScoreFeature
        - Remove StrengthSummaryFeature
        - Remove ExerciseDetailsFeature
        - Remove ExerciseInfoFeature
        - Remove WeightLiftingGoalsFeature
        - Remove WeightLiftingStatsFeature
    C: Project file organization
        - Project file organization
    D: Rename protocols
        - Rename protocols nad add dock
        - Remove MovementSummary
        - Remove WeightLiftingDisplayModel
        
### IOS-00026 Implementation SetEditGoalFeature
    A: SetEditGoalFeature
    B: Create costume symbol for add Target
    C: Validate the data in SetEditGoalFeature
    D: Save data
    E: Fetch Goal 
        - show in PersonDataFeature -> SummaryFeature
        - show in SummaryFeature -> ScoresFeature
        - show in chart in MovementDetailsFeature

### IOS-00027 TASKS file 

### IOS-00028 Add next Repository
    A: Create model/mapper/repository Fitness
    B: Create model/mapper/repository Cross
    C: Create model/mapper/repository Hero
    
### IOS-00029 Facade and Strategy
    A: Implement Facade and Strategy pattern in to SummaryFeature
    B: Implement Facade and Strategy pattern in to ScoresFeature

### IOS-00030 SubmitWorkout
    A: Create SubmitWorkout Feature
    B: Serwis - save new data to CoreData
    C: Refactor SetEditGoalFeature and SubmitWorkout
     - Initial setup: refactored workout submission using Strategy pattern with factory 
     - handling multiple submission methods based on service type
    D: WorkoutSubmission
    - Cleaning up the folder structure. 
    - Code organization into appropriate files.
    - Removed SetEditGoalFeature and SubmitWorkout features by merging them into a unified flow.
    
### IOS-00031 MovementHistory
    A: MovementHistoryFeature
     - create feature and view file
    B: NavigationDestination for MovementHistoryFeature
    - add destination
    - add createPointMark
    C: MovementHistory List 
    - Create List for movements

### IOS-00032 Activity
    A: create ActivityList 
    - create ext HKWorkoutActivityType, returns a user-friendly name for the workout activity
    - create property for real data form HK in ActivityFeature
    - create and fetch workout and HeatRate data from HK manager 
    - create HeartRateDetailsFeature
    B: HeartRateDetails 
    - create details
    - create service
    - create charts
    C: ChartXSelection
    D: HeartRate by minute list
    - tapHRMetrics
    
### IOS-00033 ActivityFeature
    A: Activity List Cell
    
### IOS-00034 Settings
    A: WorkoutScheduler - AuthorizationState

### IOS-00035 WorkoutPlaner
    A: WorkoutPlanerFeature
    - create basic feature 
    - testing WorkoutKit
    - adding costume workout to apple watch
    - testing WorkoutScheduler

### IOS-00036 WorkoutTab sandbox
    A: WorkoutFeature
    - create custom buttons
    - sandbox 
    B: WorkoutPlanerFeature
    - Create SingleWorkout
    C: WorkoutKitManager
    
### IOS-00037 MyFitnessJournal App Watch
    A: My Fitness Journal: Track heart rate & workout notes 
    - Add new target to app
    B: Splash screen
    C: WorkoutSessionFeature
    - create WorkoutSessionFeature
    - add tabs sessions
    - add NowPlayingView from WatchKit
    D: Workout flow
    - Working on workout flow
    - MainView
    - ControlsView
    - SummaryView
    E: WKAppBundleIdentifier
    - Add WKAppBundleIdentifier and WKApplication set to TRUE

### IOS-00038 Visualize the UI
    A: WorkoutSession with hardcoded data to visualize the UI
    - WorkoutMetricFeature
    - ElapsedTimeFeature
    B: SummaryView with hardcoded data
    - add SummaryMetricView
    C: ActivityRings
    - ActivityRingsView
    
### IOS-00039 Workout Manager
    A: Signing & Capabilities
    - add Background modes and HealtKit
    - Privacy - Health Share/Update Usage Description
    B: Authorization
    C: create WorkoutManager
    - create training flow
    - clean up folders
    D: SummaryView
    - display real data from workout session
    - extract elapsed time, calories, heart rate metrics
    - format summary UI using real values
    - add SummaryMetricView to show detailed stats
    - validate data received from WorkoutKit/HealthKit
    E: WorkoutType
    
### IOS-00040 ActivityRings  
    A: ActivityRings 

### IOS-00041 New Packages
    A: Add new packages to facilitate communication between the iOS and watchOS apps
    - create Commons
    - crate HealthHub
    B: Created a shared TrainingManager module 
    - create SharedModels
    C: TrainingManager @unchecked Sendable
    D: Starts mirroring the workout session to the companion iOS device.
    E: Rename iOS project name 
    - iOS - MyFitnessJournal
    
### IOS-00042 Prepare session
    A: CountDown functionality
    B: Clean up Dependency
    C: Mirroring workout view
    - WorkoutMirroringFeature and view
    - HeartRateZoneInfoFeature and view

### IOS-00043 Vision framework
    A: Implement camera 
    - testing 
    B: Text Detection with Apple’s Vision Framework
    C: implement FoundationModels
    D: Testing / Sandbox with Vision
    E: Remove

### IOS-00044 AI Structure 
     A: Create AI workout parsing structures

 📷 Zdjęcie → 📝 OCR → 🤖 AI Cleanup → 🏗️ AI Structure → ✅ Plan treningowy


### IOS-00045 Workout Creator sheet
    A: Implement a screen to manually add workouts.
    B: Working on Creator
    C: ReUsed components
    D: Add Debug Workout and scheduledWorkouts
    
### IOS-00046 WorkoutMirrorLive
    A: Create new target - WorkoutMirrorLive
    - sandbox 
    B: Sandbox
### IOS-00046 WorkoutTab
    A: Bluetooth - sandbox
    B: BLE - fitness device scanning
    C: WatchConnectivity
    
### IOS-00048 PersonSettings
    A: Create PersonSettingsFeature
    B: PersonalDataManager
    - create PersonalDataManager
    - create HealthKitQueryBuilder
    C: HealthCalculations
    - create strategy for calculate HR Max 

### IOS-00048 StatsFeature
    A: Build some new chart container and features
    - create TrainingReadinessFeature
    - SleepScoreCalculator
    - HRVScoreCalculator
    - RestingHeartRateScoreCalculator
    - ActivityLoadScoreCalculator

### IOS-00049 ContentState
    A: ContentState for charts in GroupBox 
    B: @Shared state for premiumStatus
    C: HealthMetricSummaryCard
    D: Clean nad fix ContentState

### IOS-00050 StatTab
    A: RingActivitiesSummary
    B: iOS26 UI improvements 
    C: RingActivitiesSummaryFeature
    D: ReadinessLevelColor
    E: Pull to refresh data

### IOS-00051 Foundation Models
    A: Setup & Availability Check
    - Prompt
    - Stream
    B: ReadinessAnalysisFeature
    C: Framework Translation
    D: Refactor - AsyncStream
    E: Refactor - Actor and real data
    - DataAnalyzer
    - HealthDataTool -> TrainingReadinessMetricsTool
    
### IOS-00052 Translation
    A: Stream Translation

### IOS-00053 ActivityTab
    A: Create Activity Feature
    - create ActivityClient
    - create ActivityManager
    B: List&Cell
    C: Sort by and Date range 
    - add new case for WorkoutActivityType
    D: WorkoutZoneAnalyzer

### IOS-00054 Fix
### IOS-00055 Fix
### IOS-00056 Activity details card
    A: ActivityDetailsFeature
    - Cal, METs, Avg HR, Max HR, HR Zones details 
    B: WorkoutMetricsCalculator
    - create Metrics calculator for all activity details
    C: MetricDetail
    D: LocationSection
    
### IOS-00058 Translation
    A: Add new Localizable files
    
### IOS-00059 HealthMetricSummaryDetails
    A: Add new HealthMetricSummaryDetailsCardFeature
    B: UI
    
### IOS-00060 Bugs&Improvements
    A: StatsTab
    - HRV discrepancy 
    - Formatting
    - Dates
    - Activity discrepancy

### IOS-00061 LiveActivity
    A: New target - WorkoutSessionWidget
    B: WorkoutSessionLiveActivity
    C: Refactor
    D: Coordinator
    - create Coordinator for LiveActivity in Workout session 
    - add timer to  Workout session 
    E: TimerWidget
    F: TrainingReadinessWidget

### IOS-00062 TrainingReadinessWidget
    A: Deliver data for Widget
    B: NoData state
    C: HealthKit Background Delivery

### IOS-00063 Refactor Empty States & Refresh Logic for Stats Dashboard
    A: Refactor Empty States & Refresh Logic for Stats Dashboard

### IOS-00064 Plans
    A: Workout Plans Feature
    - create Workout Plans Feature
    - Refactor Activities Tab: Add Plans Sectione
    B: Refactor ActivitiesFeature
    - Extract workout logic from ActivitiesFeature into a separate PersonalActivityFeature.
    C: Improve OCR accuracy and modernize ScanPlan button styles
    D: Add WorkoutExtractionClient strategy pattern for device-based extraction pipeline
    - Replace ScanPlanClient with WorkoutExtractionClient
    - Runtime strategy selection: on-device (OCR+FM) vs cloud (Claude API)
    - Add FoundationModelAvailability check in HealthHub
    - Add ClaudeAPIService skeleton in HealthHub
    E: Foundation models availability check

### IOS-00065 Foundation
    A: Add Foundation Models workout parsing
    B: Migrate TrainingSession and workout types to SharedModels
    C: Fix workout parsing accuracy - extract ONLY what's in OCR text
    D: ExtractedWorkout+Mapper
    E: Training Session Preview Integration

### IOS-00066 Claude api
    A: WorkoutParsingStrategy protocol
    - Define protocol for workout parsing strategies
    B: Add parsing strategy architecture
    C: Integrate strategies with TCA
    - Replace WorkoutParsingService with WorkoutParsingClient
    - Use @Dependency in WorkoutExtractionClient
    D: Implement Claude API HTTP client
    - ClaudePrompt with system/user prompts + JSON schema
    - ClaudeAPIStrategy HTTP implementation
    - API key from environment (ANTHROPIC_API_KEY)
    - Error handling (network, API, JSON decoding)
    E: Improve Claude parsing and add structured sets model   
    F: Refactor Claude API implementation                    
    - Split into separate files (strategy, models, errors)
    - Fix code review issues (force unwraps, race conditions)  
    G: Clean up model duplication and reorganize folder structure
    -  Remove ClaudeWorkoutResponse duplication
    -  Organize WorkoutParsingService folder structure
    
### IOS-00066 Plans
    A: Plans lists 
    B: PlanDetailView
    C: Key
    D: Settings

### IOS-00068 TrainingSessionEditorFeature
    A: TrainingSessionEditorFeature scaffold + metadata form
    - TrainingSessionEditorFeature (Reducer + State + Action + delegate)
    - TrainingSessionEditorView (Form: title, date, activity, location + placeholder sections)
    - AddPlanFeature: manualEntryTapped → editor, dismiss on save
    B: Warmup + Cooldown editing
    C: WOD editing
    -  add WorkoutSessionEditor
    D: ExercisePicker and ExerciseEditor
    E: Edit action to PlanDetailView  
    F: Edit action to WorkoutPreviewView
    G: Disable Save button when draft has no changes
    H: Refactor save flow and simplify exercise data model
    I: Add and remove workout or exercise
    J: Refactor/navigation
    
### IOS-00069 AI warmup/cooldown generation
    A: AI warmup/cooldown generation
    B: Refactor/unify-claude-strategy
    
### IOS-00070 Planned Workout Session
    A: WorkoutPlanScore and WorkoutSessionResult models
    B: WorkoutPlanScoreClient with temporary JSON stub
    C: Pass trainingSession from SessionFeature to SummaryFeature
    D: Workout Summary Screen
    E: PlanDetail — workout history & session entry point
    F: WOD Results section in ActivityDetailsView
    G: LiveSession with Plan
    H: Fix Keyboard and backgound

### IOS-00071 SQLiteData Architecture — UserProfile storage
    A: AppDatabase Swift Package setup
    - UserProfile domain model w SharedModels (Identifiable, Equatable, Codable, Sendable)
    - Nowy lokalny pakiet AppDatabase (obok SharedModels/Commons/HealthHub)
    - CloudKitSyncable protocol (createdAt, updatedAt, ckRecordData) — furtka iCloud
    - UserProfileRecord (@Table, flat columns, mapowanie do/z UserProfile)
    - Schema.swift (bootstrapDatabase() + DatabaseMigrator + v1_userProfile migration)
    - AppDatabase dodany jako dependency do targetu WorkoutMirrorLive
    B: UserProfile domain model + Record
    - UserProfile w SharedModels (Identifiable, Equatable, Codable, Sendable)
    - UserProfileRecord w AppDatabase (@Table, mapowanie do/z UserProfile)
    C: UserProfile feature
    - bootstrapDatabase() w WorkoutMirrorLiveApp.init()
    - UserProfileClient (save/fetch przez defaultDatabase)
    - PersonSettingsFeature: ładowanie profilu, editProfileTapped
    - PersonProfileEditFeature + PersonProfileEditView (modal edycji)
    - PersonSettingsView: wyświetlenie danych + sheet do edycji
    D: Previews
    - #Preview dla PersonSettingsView z bootstrapDatabase + seed data
    - #Preview dla PersonProfileEditView z bootstrapDatabase + seed data

### IOS-00072 Training plans and session results persistence (SQLiteData)
    A: Records in AppDatabase
    - TrainingSessionRecord (@Table, hybrid: flat scalars + nested structures as JSON BLOB)
    - WorkoutPlanScoreRecord (@Table, resultsData as JSON BLOB)
    - Migrations v3_trainingSession + v4_workoutPlanScore in Schema.swift
    B: TrainingSessionClient
    - save / fetchAll / delete via defaultDatabase
    C: WorkoutPlanScoreClient — replace JSON storage with SQLite
    - Remove WorkoutPlanScoreStore (JSON actor)
    - liveValue via defaultDatabase on WorkoutPlanScoreRecord
    D: PlansFeature — load/save from SQLite
    - Replace @Shared(.inMemory) with TrainingSessionClient
    - fetchAll on viewDidAppear, save on delegate(.saved), delete
    E: SummaryFeature — save WorkoutPlanScore on End Workout
    - Build WorkoutPlanScore from resultInputs + trainingSession + hkWorkoutId
    - workoutPlanScoreClient.save() before dismiss()

### IOS-00073 Watch App HR Sensor Mirror
    - branch: `feature/IOS-00073`
    - plan: `PLANS/IOS-00073-Watch-HR-Sensor-Mirror.md`
    
    A: feat(SharedModels): add WatchWorkoutEvent codable enum
    B: feat(HealthHub): extend WatchConnectivityManager with bidirectional event stream
    C: feat(watch): add HRQueryClient for HealthKit HR reading without workout session
    D: feat(watch): add WatchConnectivityClientAW dependency
    E: feat(ios): extend WatchConnectivityClient with workout event send/receive
    F: feat(ios): trigger and receive watch events in WorkoutMirroringFeature
    G: feat(watch): add HRMirrorFeature and HRMirrorView
    H: feat(watch): wire HRMirrorFeature into MainFeatureAW navigation

### IOS-00075 iPhone-primary workout session architecture (WWDC25)
    - branch: feature/IOS-00075
    - plan: PLANS/IOS-00075-Workout-Session-Architecture-Refactor.md

    A: refactor(HealthHub): remove isWatchPrimary flag — iPhone always calls finishWorkout()
    B: feat(HealthHub): add addHeartRateSample — Watch HR injected into iPhone's HKLiveWorkoutBuilder
    C: fix(HealthHub): reset metrics and workoutSessionIsRunning in prepareWorkout
    D: feat(ios): add addHeartRateSample to SessionClient, remove setWatchPrimary
    E: feat(ios): forward Watch HR to HKLiveWorkoutBuilder in SessionFeature
    F: fix(ios): add sessionStateStream cancel ID — no more duplicate effects on second run
    G: fix(watch): discard instead of finish — iPhone is the canonical HKWorkout owner
    H: fix(watch): session.end() moved outside do/catch — always called regardless of endCollection result
    I: fix(HealthHub): incomingWorkoutEventStream creates a new stream per subscription — second workout now receives HR from Watch
    J: fix(watch): guard against forwarding tick/pause/resume to nil hrMirror destination

### IOS-00076 Small Fixes   
    - Watch scanning overlay
    - HR zone % 
    - SummaryView metric card layout

### IOS-00077 Workout deletion & activity improvements
  - Swipe-to-delete in activities list (TCA AlertState pattern)                                                        
  - Discard workout button in SummaryView
  - HealthKit deletion error handling (errorAlert)
  - Pull-to-refresh in activities list          
  - SummaryFeature split into separate files                        
  - Localization fixes

### IOS-00079 Watch-primary + HealthKit mirroring architecture
    - branch: `feature/IOS-00079-watch-primary-mirroring`

    A: feat(watch): WatchAppDelegate + WorkoutConfigurationStream — Watch auto-launch
        - WKApplicationDelegate.handle(_:) forwards HKWorkoutConfiguration to TCA via singleton AsyncStream
        - @WKApplicationDelegateAdaptor in WorkoutMirrorApp
        - Watch app comes to foreground automatically when iPhone calls startWatchApp(toHandle:)
    B: feat(watch): WatchWorkoutSessionClient — Watch-primary HKWorkoutSession
        - Watch owns HKWorkoutSession + HKLiveWorkoutBuilder
        - startMirroringToCompanionDevice() → iPhone receives mirrored session via workoutSessionMirroringStartHandler
        - HR forwarded to iPhone via sendToRemoteWorkoutSession (HealthKit channel, not WatchConnectivity)
        - sessionStateStream: AsyncStream<HKWorkoutSessionState> for pause/resume sync
        - stopActivityAndWait: withCheckedContinuation awaits delegate .stopped before endCollection
        - workoutFinished flag guards against double-save (race between end() and .ended safety-net)
    C: feat(watch): HRMirrorFeature — session lifecycle + pause sync
        - sessionStateChanged action syncs isPaused when iPhone initiates pause via mirrored session
        - view(.pauseResumeTapped) manages subSecondTimer directly (restart on resume, cancel on pause)
          — prevents timer stall when Watch initiates resume (isPaused already cleared before delegate fires)
        - sessionStateStream cancellable added to .start / .stop
    D: feat(ios): AppFeatureAW — dual-path workout start
        - workoutConfigurationReceived: starts HRMirrorFeature before WC event arrives (auto-launch path)
        - workoutStarted: falls back to WC path if Watch app was already running
    E: fix(HealthHub): WCSession activation race condition
        - initializeWatchConnectivity() suspends via withCheckedContinuation until activationDidCompleteWith fires
        - checkWatchStatus() now always reads correct isPaired value
    F: fix(ios): double endWorkout() crash in iPhone-standalone mode
        - ControlsFeature.endWorkoutButtonTapped returns .none — SessionFeature owns the full end sequence
    G: fix(ios): CountDownClient routed through WorkoutModeRouter
        - CountDownClient previously called DefaultWorkoutManager.startWorkout() directly
        - In Watch-primary mode this failed (no iPhone session prepared)
        - SessionClient.startWorkout added, routed as no-op in watchPrimary / real call in iPhoneStandalone
    H: refactor: strategic log cleanup
        - Removed high-frequency prints (workoutTick, HR metrics — fired every 100ms–1s)
        - Unified prefix format: [WatchSession], [WC], [AppFeatureAW], [HRMirrorFeature], [TrainingManager], [SessionFeature]
        - Added targeted logs for critical bugs: workoutFinished flag, stopActivityAndWait, sessionStateChanged, pause sync

### IOS-00080 OSLog unified logging
    - branch: `feature/IOS-00080-oslog-unified-logging`

    A: feat(SharedModels): AppLogger — centralized Logger instances
        - AppLogger.swift w SharedModels/Sources/SharedModels/Logging/
        - subsystem: com.ss.WorkoutMirror (filtrowanie w Console.app)
        - 6 kategorii: watchSession, hrMirror, appAW (Watch) + session, trainingManager, wc (iPhone/Shared)
        - dostępny na iOS 18 + watchOS 11 — oba targety przez jeden plik
    B: refactor(watch): replace print() → Logger w Watch targets
        - WatchWorkoutSessionClient: Logger.watchSession (.info lifecycle, .error failures, .debug simulator)
        - HRMirrorFeature: Logger.hrMirror (.info sessionStateChanged, .debug already-running guard)
        - AppFeatureAW: Logger.appAW (.info workoutConfiguration/workoutStarted/workoutEnded/dismiss)
    C: refactor(ios): replace print() → Logger w iPhone targets
        - SessionFeature: Logger.session (.info viewDidAppear/mode/startWatchWorkout, .error fallback, .notice hrTimeout)
        - SessionClient/WorkoutModeRouter: Logger.session (.info mode-switch, endWorkout/startWorkout no-op)
        - DefaultTrainingManager+iOS: Logger.trainingManager (.info mirrored-session/startWatchApp, .error queries)
        - TrainingSessionStateControl: Logger.trainingManager (.info pause/resume/end, .notice no-session guards)
    D: refactor(healthhub): replace print() → Logger w WatchConnectivity
        - DefaultWatchConnectivityManager: Logger.wc (.info activation/stop, .error not-activated, .notice transferUserInfo fallback)
        - WatchConnectivity+Delegate: Logger.wc (.info activated/reachability/events, .error decode-fail)
        - workoutTick pomijany na obu stronach (send + decode guard) — brak szumu co sekundę

### IOS-00081 Analytics Tab — chart animations & refactor
        A: Chart drawing animations (mask left-to-right for lines, bottom-to-top for bars)
        B: TCA Result pattern refactor — 1 send per .run in all 4 reducers
        C: File split (Feature + State + Action + Model) + HKWorkoutActivityType.color to SharedModels
        D: Selection dimming + annotation popup (StepWidget/RHR detail pattern)
        E: Fix scroll jump and flicker on metric switch
        F: Fix force-unwrap + stale selectedDataPoint on refresh
    
### IOS-00082 Workout Session — landscape redesign & Liquid Glass                                                                
      - Fullscreen landscape layout z GeometryReader (75/25)    
      - iOS 26 .glassEffect() na kartach metrycznych                                                                               
      - Gradient strefy HR z czarnym tłem na dole   
      - Dark mode wymuszony podczas sesji                                                                                          
      - Fix pause/play — poprawna kolejność startWorkout() / .closeView
      - Live Activity lock screen — dwukolumnowy layout z glass   

### IOS-0083 Exercise-Analytics-plan

### IOS-00084 Summary & Activity Details — per-set tracking                   
      A: Per-set input end-to-end                                             
        - per-set table (Set | Reps | kg) in Summary for strength/olympic     
        - per-set table in Activity Details (read-back from DB)               
        - score (max weight) derived from set entries                       
      B: Persistence                                                          
        - new column `setsData` BLOB (JSON-encoded [SetEntry])
        - new column `workoutSessionResultId` UUID (disambiguates multiple WODs of the same wodName)                   
        - fix Draft init in `ExerciseLogClient.save` (was silently dropping setsData)                                                                     
        - fix `ExerciseSessionDraft.init(exercise:)` — carry over plannedSets 
        - fix `mergeUpdatedInputs` — carry over sets + derive actualWeight/Reps                                                             
      C: AI parsing                                                         
        - bench press aliases extended (close-grip, wide-grip, incline, decline, DB / dumbbell variants)                                    
        - negative example in ClaudePrompt for Back Squat + Rest pattern(probabilistic fix, not deterministic)                              
        - `parsedDescription` parser handles bare "Scaling:" prefix (was only catching "Info: Scaling:")                                
        - re-parser info → plannedSets in ExerciseEditor save (so user typing "5x5 @80" in Notes generates 5 input rows)          
        - extractWeightKg regex extended — accepts "@80" without "kg"
      D: UI polish                                                            
        - hide actual-values table when WOD is fully untouched
        - drop duplicate exercise name in single-exercise table               
        - Edit + Info buttons trailing-aligned, shared `.bordered` style      
        - info menu shows edit window deadline                                
      E: Commons                                                              
        - `DateTimeFormatter.mediumDateShortTime` (reused by info menu)     
      F: Docs                                                                 
        - `ExerciseLog` full property documentation                           
        - `ClaudeWorkoutMapper` diagnostic prints (RAW / CLEANED / DECODED) 

### IOS-00085 Watch session recovery & standalone end
    - Recovery dialog przy starcie Watch app gdy zostanie stuck workout session
    - Standalone Stop button na Watch (long-press 1.5s + haptic)
    - iPhone automatycznie przechodzi do summary po Watch-initiated end
    - 5 nowych kluczy lokalizacji (EN/PL)

### IOS-00086 Stats — improve refresh UX across all cards

### IPad-0087 Gym Room — iPhone join flow with synthetic HR for PoC
    A: iPad target enabled + Bonjour/local network config + GymRoomView scaffold
    B: PeerMirrorClient + Service — MultipeerConnectivity transport with host/peer separation
    C: GymRoomFeature + live grid view with AthleteTile components
    D: JoinLiveClassFeature — iPhone discovery + synthetic HR forward (real Watch HR moved to IPAD-0099)
    E: UI polish & Polish translations — Liquid Glass, View Facade refactor, adaptive grid, real user profile fetch

### IOS-00088 Workout iOS 26 Hybrid Architecture
    A: WorkoutSession foundation — iPhone-primary tor + Apple Fitness-style startup
    B: TrainingSessionStateControl — AsyncSequence end-flow instead of polling 
    C: SessionFeature/Watch — HK channel for .workoutEnded in Watch-primary mode
    D: LiveActivity — Liquid Glass on Activity Lock Screen card
    E: CleanUp
    
### IOS-00089 WWDC25 compliance gaps
     A: Crash recovery for iPhone-standalone  
     B: CountdownStart over HK channel   
     C: WorkoutTick over HKchannel (with measurement spike) 

### IOS-00090 AI-driven workout type classification
    - branch: `dev/IOS-00090/IOS-00090`

    A: Extend Claude prompt with workoutType classification
    B: Add workoutType to ExtractedWorkout with decoder fallback
    C: Propagate classified type via mapper to TrainingSession
    D: Dynamic icon in Start Workout button
    E: Workout type header in CountDown view

### IOS-00091 Workout sync watchPrimary race condition fix
    - branch: `dev/IOS-00091/IOS-00091`

    A: Reset workoutFinished flag on save failure (safety-net recovery)
    B: Add workoutUUID payload to .workoutSaved event
    C: Historical HK fetch before anchored observer in handleWorkoutEndIOS
    D: Direct HK fetch fallback in getWorkoutSummary (watchPrimary)
    E: TASKS.md + memory note documentation

### IOS-00093 Finalize iPhone-standalone integration
    - branch: `dev/IOS-00093/IOS-00093`

    A: Stopwatch — `elapsedTimeAt` reads `elapsedTracker` (both modes, replaces nil legacy `manager.builder`)
    B: HK conflict — drop legacy `manager.setSelectedWorkout` to avoid parallel HKWorkoutSession (code=8 "Another session is starting")
    C: Summary — actor cache in WorkoutModeRouter subscribes `iPhoneSession.workout` + `metrics` streams for sync getWorkoutSummary
    D: Gym Room HR — JoinLiveClass routes through `SessionClient.workoutMetricsStream()` (per-mode DI replaces direct `trainingManager`)
    E: Cleanup — explicit `.countdown` send in iPhone-standalone main, remove diagnostic logs, fix `unreachable` typo, legacy warning block over `@Dependency(\.workoutManager)`

### IOS-00094 Cleanup legacy WorkoutManager + iOS 26 deployment uplift
    - branch: `dev/IOS-00094/IOS-00094`

    A: Remove @available(iOS 26.0, *) guards (iPhone session + router)
    B: Replace legacy workoutManager fallbacks with iPhoneSession-driven flow
    C: Remove dead Watch-as-HR-sensor flow (3-target synchronized: iPhone + Watch + HealthHub)
    D: Remove @Dependency(\.workoutManager) + LEGACY warning block
    E: Remove orphan Features/+AppTab/ + raise deployment to iOS 26 (Package.swift × 4 uplift, @available cleanup)
    G: Remove legacy WorkoutManager (HealthHub WorkoutManager/ folder + Manager+iOS/ folder + Dependencies+Key cleanup + stale comments///)
    I: fix PeerMirror peerEventsStream multicast (view re-mount lost events)

### IPAD-00088 GymRoom modularization — PeerMirror package + GymRoomDisplay target
    - branch: `dev/IPAD-00088/IPAD-00088`

    A: PeerMirror package extraction 
    - create standalone package from HealthHub, organize BLE delegates, fix Swift 6 races 
    B: GymRoom standalone iPad app target
    - fix Info.plist multiple-commands conflict (synchronized folder membership exception), wire OSLog import for Logger.gymRoom, BLE permission descriptions in Info.plist
    C: PeerMirror samplesStream multicast
    - replace stored single-stream with [UUID: Continuation] registry + broadcastSample helper (mirrors peerEvents fix from IOS-00094-I), prevents HR sample loss after SwiftUI view re-mount

### IPAD-00089 Peer identity + QR access control + reconnect grace
    - branch: `dev/IPAD-00089/IPAD-00089`

    A: Stable peer deviceID foundation
    - rename HRSamplePayload.userID → deviceID, JoinLiveClassFeature+State userIDString → deviceIDString (AppStorage key joinLiveClassUserID → joinLiveClassDeviceID), drop dead UUID fallback, add computed var deviceID: UUID — surrogate key ready for host indexing in subtask B
    B: Host indexes by deviceID
    - PeerEvent reshaped (.connected(deviceID:nick:), .disconnected(deviceID:)), PeerMirrorBLEHostSession: connectedCentrals keyed by deviceID + centralToDevice reverse lookup map + PeerInfo struct, AthleteTile.id: UUID + nick: String, PeerMirrorBLEPeerSession emit sites updated (4 call sites use peripheral.identifier as deviceID since peer ignores payload). Reconnect detection + nick collision fixed.
        
    - QRSessionPayload Codable (token/iPadID/gymName/createdAt) in SharedModels, QRCodeView with CIFilter.qrCodeGenerator + .interpolation(.none) + static CIContext + CGImage Image(decorative:) (no UIKit), State adds @Shared iPadIDString + sessionToken UUID? + gymName + isQRVisible, GymRoomFeature: startTapped generates UUID(), endTapped nils it, toggleQR flips visibility, GymRoomView corner overlay with qrCard/qrToggleButton + JSON payload encoder (ISO-8601 dates).
    C2: iPhone QR scanner + camera permission
    - QRScannerView (UIViewControllerRepresentable) + ScannerViewController (AVCaptureSession + AVCaptureMetadataOutput .qr + AVCaptureVideoPreviewLayer), lazy camera permission request (pre-check authorizationStatus, requestAccess only on notDetermined, log on denied/restricted), startRunning on background queue (avoid 200ms main thread block), stopRunning on viewWillDisappear (battery + red indicator). One-shot scan: first detection stops session and fires onScanned callback. NSCameraUsageDescription added to WorkoutMirrorLive/Info.plist. Standalone — not integrated with JoinLiveClassFeature (deferred to C3).
    C3: Handshake with sessionToken + reject logic
    - HRSamplePayload +sessionToken: UUID, PeerMirrorClient.startAdvertising signature (displayName, sessionToken) async, PeerMirrorService.startAdvertising(displayName:sessionToken:), PeerMirrorBLEHostSession init param currentSessionToken + didReceiveWrite guard payload.sessionToken == currentSessionToken (mismatch = warning log + skip onSample + no .connected emit), GymRoomFeature passes state.sessionToken in startAdvertising call. JoinLiveClassFeature: scannedQRPayload + isShowingScanner state (ephemeral, reset on leave), view(.qrScanned(jsonString:)) decodes JSON + closes scanner + starts BLE handshake, view(.scannerDismissed) handles swipe-down cancel, peerConnected uses scannedQRPayload.token in HRSamplePayload (guard against missing token). JoinLiveClassView: original idle (icon + Join button) restored, .fullScreenCover binding to isShowingScanner shows QRScannerView with close button — tap Join opens scanner, scan auto-triggers join (sam akt scanowania = wybór klasy).
    D: Reconnect grace period (2 min)
    - PeerEvent +.suspended(deviceID:nick:) + .reconnected(deviceID:nick:), PeerMirrorBLEHostSession emits .suspended in didUnsubscribeFrom (not .disconnected), PeerMirrorService disconnectingPeers buffer [UUID: Task] + broadcastPeerEvent orchestration: .connected with pending timer → cancel + emit .reconnected, .suspended → forward + startGraceTimer(120s — covers toilet/water break), .disconnected → cancel pending timer + forward, stopAdvertising cancels all timers + emits .disconnected for each pending peer (cleanup). AthleteTile.state: TileState enum (.live/.reconnecting), GymRoomFeature actions peerSuspended/peerReconnected/peerDisconnected handle 3 lifecycle phases. AthleteTileView .saturation(0.3) + black 30% overlay with ProgressView spinner when .reconnecting. JoinLiveClassFeature peer-side ignores .suspended (own retry backoff exists), maps .reconnected → .peerConnected.
    E: PL localization sweep for IPAD-00089 strings
    F: Graceful disconnect via endOfClass payload
    - HRSamplePayload +endOfClass: Bool = false (default for normal HR updates, true for goodbye). JoinLiveClassFeature sends goodbye payload in two paths: .leaveTapped (explicit user exit — 300ms delay before stopBrowsing so BLE write lands) + after workoutMetricsStream natural termination (HK workout end e.g. Watch end-of-class). PeerMirrorBLEHostSession.didReceiveWrite checks payload.endOfClass FIRST: graceful = remove peer immediately + emit .disconnected (skip .suspended + 2min grace period). UX: Leave button on iPhone or Watch end-of-workout now removes tile instantly from iPad instead of leaving 2min reconnecting spinner. Out-of-range disconnect (no goodbye sent) still triggers grace period as designed.

    G: iPad END Class confirm dialog
    - TCA AlertState pattern: GymRoomFeature.State +@Presents var alert: AlertState<Action.Alert>?, Action +case alert(PresentationAction<Alert>) + nested Alert.confirmEnd enum. View(.endTapped) presents alert (title "End class?", message "All athletes will be disconnected.", destructive "End" + cancel "Cancel"). alert(.presented(.confirmEnd)) runs original end logic (stopAdvertising + clear state). GymRoomView .alert($store.scope(state: \.alert, action: \.alert)) modifier. Reducer body chained with .ifLet(\.$alert, action: \.alert) for presentation lifecycle. Prevents accidental tap mid-class breaking the whole session.

    H: Bi-directional class lifecycle (host→peer broadcast + peer self-reset)
    - PeerEvent +case classEnded. PeerMirrorBLEHostSession.stop() calls broadcastClassEnded() FIRST — peripheralManager.updateValue(Data([0xFF]), for: hrCharacteristic, onSubscribedCentrals: nil) (BLE notify broadcast). PeerMirrorBLEPeerSession+CBPeripheralDelegate.didUpdateValueFor detects sentinel byte (1 byte = 0xFF) on hrCharacteristic → emits PeerEvent.classEnded. PeerMirrorService.broadcastPeerEvent handles .classEnded: cancel all pending grace timers + forward to consumers. JoinLiveClassFeature: peerEventsStream switch routes .classEnded → .classEndedReceived action. Post-loop in peerConnected effect emits .workoutEnded action (after sending goodbye payload). Both .classEndedReceived AND .workoutEnded share body: phase=.idle + scannedQRPayload=nil + isShowingScanner=false + stopBrowsing + delegate.didLeave (toolbar icon disappears). GymRoomFeature peerEventsStream switch adds .classEnded → break (host-side no-op, iPad already knows it's ending). Solves two symmetric problems: (1) iPad END → iPhone immediately resets (was stuck in .searching), (2) Watch end workout → iPhone immediately resets (was stuck in .connected requiring manual Leave).

### IPAD-00090 GymRoom class management space (history + creation)
    - branch: `dev/IPAD-00090/IPAD-00090`

    A: GymRoom UI refactor — NavigationSplitView + 2 sidebar (Classes / History)
    B: Database schema — 3 tables (gymClassRecords, classSessionRecords, athleteSessionRecords) + 4 indexes + migration v7_gymRoom
    C: LiveClass persistence — GymClassClient (8 closures) + bootstrap database + HR buffer + 30s timer flush + endAthlete with analytics. Plus endSession cancellation fix (race condition w confirmEnd — `delegate.classEnded` emit'owany w środku `.run` po `await endSession()`).
    D: ClassHistory list — reverse-chrono z empty state + date labels (Today/Yesterday/d MMM) + duration formatter ("Xh Ym" / "Xm Ys" / "Ongoing").
    E: ClassHistoryDetail charts 
    - top stats banner (athletes count + duration + total kcal + avg HR) + HR over time toggle (Per athlete cards / Combined multi-series) + Calories bar chart (sorted desc). Pie chart "Time in zones" removed per user UX decision — data still computed w ClassAnalytics dla future use.
    - ClassCreation sheet — TextField name + location, hasSchedule + DatePicker, maxParticipants Stepper z BLECapacityClient device-aware default (iPad Pro M-series = 16, Air = 12, etc.) + inline error gdy exceeds device limit.
    -  UI poprawki ClassCreation — `@FocusState` + `simultaneousGesture(TapGesture)` (tap-outside dismisses klawiaturę) + keyboard toolbar "Done" + `submitLabel(.next)` / `.done` flow + `.interactiveDismissDisabled()` (sheet zostaje aż explicit Cancel/Save).
    F: Final cleanup + cascade delete
    - PL localization sweep
    - Cascade delete template'a (kasuje też powiązane sesje + athlete records) z alert confirmation
    G: ClassDetail actions menu
     - ellipsis toolbar z Edit (prefilled sheet, upsert) + Delete (cascade z alert confirmation). Reuse ClassCreationFeature dla edit mode.
    H: Delete z History 
    - swipe-to-delete sesji w ClassHistoryView + ellipsis menu w ClassHistoryDetailView (na razie 1 akcja Delete, ready na Share/Export future). Oba z alert confirm. Cascade kasuje athleteSessionRecords + classSessionRecord (template nietknięty). Bez Edit — sesje są historical fact, immutable.

### IPAD-00091 Team and athlete card
    - Per-athlete HR chart
    - Layout athlete card
    - Insufficient data placeholders
    - Preview infrastructure

### IPAD-00092 Peer connection robustness & diagnostics
    - branch: `dev/IPAD-00092/IPAD-00092`

    A: BLE peer resume on reconnect — `findAthlete` + `resumeAthlete` w GymClassClient. Jeden athleteSessionRecord per (sessionId, deviceID) niezależnie od liczby disconnect/reconnect w trakcie zajęć.
    B: Lazy athlete creation — bez fake placeholder maxHR=190. LiveClassFeature tworzy DB record dopiero przy pierwszym realnym samplu (z payload.maxHR).
    C: TileState.loading + UI overlay — ProgressView + "Łączenie…" w AthleteTileView do czasu odebrania pierwszego sample (informuje że peer connected ale jeszcze nie ma HR).
    D: GymRoomFileLogger — actor singleton, plik `ipad_gymroom_log_<timestamp>.txt` per sesja, eksport do Files.app (UIFileSharingEnabled + LSSupportsOpeningDocumentsInPlace w Info.plist). Logi: join/handshake/resume/suspend/reconnect/leave/end.
    E: Force-end ongoing sessions z History — swipe action "Zakończ zajęcia" gdy `endedAt == nil` (workaround dla sesji których iPad nie zamknął cleanly). + ViewState (.loading/.success/.failed) dla ClassesList i ClassHistory.
    F: Charts polish — combined chart Y-axis `includesZero: false` (tighter range), per-athlete insufficient data placeholders (5-min threshold) z różnymi SF Symbols per chart type.

### IOS-00095 Workout post-mortem — manual link plan & enter results
    - branch: `dev/IOS-00095/IOS-00095`

    Escape hatch z History dla scenariusza gdy live `.saving → .summary` flow zawiódł (np. WC reachability=false po endWorkout). User otwiera workout z History i ręcznie podpina plan + wpisuje wyniki — identyczne zachowanie jak happy path (ten sam `SummaryFeature`, te same writes do `WorkoutPlanScoreRecord` + `ExerciseLogRecord`). Brak nowej migration — model już ma `WorkoutSessionResult.note` (per-WOD) i `ExerciseLog.note` (per-exercise).

    A: SummaryFeature manual init — `State.manualEntry(summary:trainingSession:hrBuffer:phaseTimestamps:existingResults:)` static factory. Reducer `.viewDidAppear` guarduje `.checkSummary` gdy state pre-filled (skip 10s timeout + 40-attempt poll). Backward-compat z happy path: `init()` zachowany, member-wise auto-init dla previews działa.
    B: WorkoutSummaryLoader (HealthHub) — bezstanowa utility, mapuje `HKWorkout → WorkoutSummary` + fetch'uje `[(date: Date, bpm: Double)]` HR samples z HealthKit dla `workout.startDate...endDate`. Jedno query (samples), average HR liczone w Swift z `samples.map(\.bpm).reduce(0,+) / count`.
    C: TemplatePickerFeature — nowa feature wybór `TrainingSession`. Sheet z listą template'ów (Liquid Glass cards jak PlansView). Tap karty → sheet z `WorkoutDetailContent` (shared component, bez Edit/Start/History). Toolbar "Wybierz" emit `.delegate(.didSelectTemplate)`. `@ViewAction` pattern.
    D: Entry point w ActivityDetailsFeature — toolbar "Podpnij plan" (gdy `planScore.loadState == .notFound`). Po wyborze template'a: `WorkoutSummaryLoader.loadComplete` ładuje summary+hrBuffer → push SummaryFeature w manual-init mode.
    E: Edit mode — toolbar "Edytuj wynik" (gdy `planScore.loadState == .loaded(score)`). Pre-fill `SummaryFeature.State.resultInputs` z `score.results` przez `existingResults: [WorkoutSessionResult]?` param w manual init. Reducer `.viewDidAppear` skip remappingu z template'a gdy resultInputs non-empty.
    F: SetInputFeature TextField fix — bonus: usunięty ifLet warning dla `.setInput(.presented(.view(.updateExerciseWeight)))`. Migracja 4 TextField'ów z `Binding(get:set:)` + `send(.updateXxx)` na direct mutation `store.exercises[i].X = ...` przez BindingReducer. Usunięte 4 view actions z Action enum (no longer needed).
    G: Code review fixes (post-merge polish) — `WorkoutSummaryLoader.loadComplete` zwraca tuple `(summary, hrBuffer)` jednym HK query'em (-50ms latency vs 2× round-trip). TemplatePicker migrated na `@ViewAction` pattern (compile-time enforcement view ≠ delegate/internal actions). PL localization sweep dla nowych stringów.
    H: Data loss prevention w manual entry — `isManualEntry` flag, Discard ukryty (kasował HKWorkout), Cancel button w toolbar.
    I: HR range chart w ActivityDetailsView — sekcja "Tętno minuta po minucie" z range bars + gradient color per HR zone + long-press scrub.
    J: TemplatePicker UX polish — Plans-style card layout, sheet preview używa `WorkoutDetailContent`, accessibilityLabel, divider.

### IOS-00096 SummaryView decomposition — WODScoringFeature child + view extract
    - branch: `dev/IOS-00095/IOS-00095` (kontynuacja, sugerowany osobny PR)

    Refactor monolithic `SummaryView` (880 linii) i `SummaryFeature.State` (4 paralelne arrays). Decomposition: WOD scoring jako TCA child feature + extract loading/toolbar/previews do osobnych plików. Po refactor SummaryView ~635 linii (-245), reszta w 3 extension plikach.

    A: WODScoringFeature foundation — child feature per-WOD: `State { wodIndex, result, showResults, showNotes, exercisesEdited }` + BindableAction + delegate `requestEditExercises`. Stand-alone testowalna.
    B: SummaryFeature refactor — 4 paralelne arrays (`resultInputs/showResults/showNotes/exercisesEdited`) → jeden `IdentifiedArrayOf<WODScoringFeature.State>`. `forEach` scope + delegate handling.
    C: SummaryView call sites adapt — `store.X[i]` → `store.wodScorings[id: i]?.Y`. 15 touchpointów, ForEach przez wodScorings.
    D: View extract — `SummaryView+Toolbar.swift`, `+LoadingStates.swift`, `+Previews.swift` jako osobne extension files.

### IOS-00097 HR formula picker — user-selectable maxHR formula + per-workout snapshot freeze
    - branch: `dev/IOS-00097/IOS-00097`

    Previously hardcoded `.nes` for all maxHR calculations. Ticket: user selects formula in Settings (Tanaka/Nes/Gulati/Fairbarn/Classic) with preview values + descriptions. Per-workout snapshot freeze: changing the formula only affects NEW workouts; historical workouts keep the formula from their first calculation.

    A: New formulas — Tanaka (208−0.7×age, modern standard), Gulati (206−0.88×age, female-calibrated), Classic as standalone struct (220−age, instead of reusing FairbarnUnknown).
    B: HRFormulaType extend + DefaultHeartRateCalculator dispatch — 2 new cases + ClassicFormula route.
    C: File rename — `FairbarnUknowFormula.swift` → `FairbarnUnknownFormula.swift`.
    D: HRFormulaSettingsFeature + View — DisclosureGroup list with preview maxHR per formula + description + target audience badge. Gulati hidden for males (`isAvailable(for: BiologicalSex)`).
    E: @Shared(.appStorage("hrFormula")) persistence + MaxHeartRateClient integration — choice persists across restarts, propagates instantly.
    F: Snapshot freeze — `WorkoutHRSnapshotRecord` + migration v8 + `WorkoutHRSnapshotClient` + `MaxHeartRateClient.forWorkout` refactor (fetchOrCreate). CloudKit sync via CloudKitSyncable.
    G: PersonSettings entry — "Formula maxHR" row shows current value, tap → push picker. PL localization sweep for "Tętno i aktywność" section.

### IPAD-00093 GymRoom peer reconnect robustness — pending connect + search timeout
    - branch: `dev/IPAD-00093/IPAD-00093`

    A: Host grace period 2→5 min (PeerMirrorService.gracePeriodSeconds)
    B: DEBUG BLE peer diagnostics to workout file log (fileLog seam, #if DEBUG)
    C: Pending-connect reconnect to known host (retrievePeripherals) — fixes stuck "searching" (RSSI gate + allowDuplicates trap)
    D: Peer search timeout → .connectionLost state with "Scan to rejoin" (symmetric to host grace)

### IOS-00098 Workout end-flow — primary-device summary + deferred results entry
    - branch: `dev/IOS-00098/IOS-00098`
    - plan + pełna historia bugów: `PLANS/IOS-00098-endflow-primary-summary.md`
    - research: Apple docs / WWDC25 #322 / sample iOS 26 — zasada "summary pokazuje właściciel sesji"

    A: Send timeout — guarded `sendToRemoteWorkoutSession` (3s + retry, Apple bug 769355), oba kierunki
    B: Stale-session identity guards — delegaty HKWorkoutSession na iPhonie ORAZ Watchu (spóźniony `.ended` starej sesji odpalał safety-net na nowym builderze)
    C: Auto-link plan↔workout — app-level listener `.workoutSaved(UUID)` + `PendingPlanLink` (`.fileStorage`, przeżywa kill). Po drodze: WC event stream przepisany na multicast ("latest-wins" zabijał równoległych subskrybentów — listener głuchł przy starcie treningu)
    D: Watch mini-summary z `finishWorkout()` (layout jak legacy TrainingSummaryView, `presented(nil)` = uczciwe "Workout ended" bez zielonego checka) + fix zapisu: reset `workoutFinished` per-workout (trening #2+ w tej samej sesji apki NIE zapisywał się — zweryfikowane logami, 66-min siłowy przepadł)
    E: Watch-primary End → teardown + auto-dismiss, bez ekranu pośredniego (rewizja: interstitial skasowany). Wycięta maszyneria oczekiwania: 10s timeout `.workoutSaved` + poll 40×3s + SUMMARY FAILED; standalone: bounded retry 5×1s
    F: Historia — badge "Uzupełnij wyniki" (chip przy dacie) + wejście w manual entry z pre-podpiętym planem; 3 stany toolbara (Podpnij plan / Uzupełnij wyniki / Edytuj wynik)
    G: Connection-lost — banner "trening trwa dalej", wstrzymanie WYSYŁEK ticków (licznik tyka — inaczej zegar Watcha cofałby się po reconnect), End → alert "zakończ na Watchu" (per Apple docs), S4 (koniec+zapis przy martwym linku → uczciwe domknięcie), wskaźnik w Dynamic Island

    * Refresh przez OBSERWACJĘ zamiast ręcznych triggerów: lista = `HKAnchoredObjectQueryDescriptor` observer (HealthKit pcha zmianę po syncu); badge = `@FetchAll` (pierwsze użycie SQLiteData observation w projekcie); tabela score = refetch na dismiss formularza
    * Code review 3 agentami (concurrency / architektura TCA / data flows): naprawiony CRITICAL (brak NSLock na multicast dict w TrainingManagerze) + wszystkie klastry MAJOR A–E (plan-link false claiming, launch race listenera, wyścigi konsumpcji na Watchu, delivery-aware End, refresh storm) + paczka drobnych; szczegóły w planie
    * Sweep komentarzy PL→EN w zmienionych plikach (konwencja: komentarze po angielsku, polski tylko w stringach UI)

### IPAD-00094 Class history HR chart — measurement-gap UX + scrub accuracy
    - branch: `dev/IPAD-00094/IPAD-00094`
    - target: GymRoom (iPad); zgłoszenie: przerwa w pomiarach (zawodnik wybiegł z sali) rysowała nurkowanie do 0 i "most" przez lukę

    A: Zero-sample filter przy dekodowaniu — artefakty rozłączenia (bpm=0) nie ciągną już linii/słupków do zera (naprawia oba wykresy + minuteRanges jednym filtrem u źródła)
    B: Gap-aware segmentation (próg 60 s, `AthleteSummary.maxContinuousSampleGap`) — combined LineMark dzielony na osobne serie per segment: przerwa = dziura, nie mostek. Prekomputowane w `athletesLoaded` (wzorem `minuteRanges`); helper `athleteHRLines` w +Chart.swift (limit type-checkera)
    C: Karty per-athlete — cieniowane pasmo przerwy (`RectangleMark`, krawędzie przyciągnięte do siatki minutowej — surowe timestampy nachodziły na sąsiednie słupki) + notka legendy "Brak pomiaru — zawodnik poza zasięgiem" (tylko gdy przerwa istnieje)
    D: Scrub na combined — tolerancja 30 s w `nearestSample` (koniec pokazywania wartości z cudzej minuty dla zawodników nieobecnych/w przerwie); annotation pokazuje WSZYSTKICH: obecni z BPM + %HR max (snapshot maxHR, cap 100%), nieobecni z "—" wyszarzeni na końcu listy
    E: Preview — dropout Marka (min 12–18) w generatorze danych + dedykowany wariant "Per athlete · measurement gap"
    F: Filtr "HR Zones" na wykresie zbiorczym (Myzone-style) — GroupBox "Wszyscy" z nagłówkiem tytuł + menu `…` + divider (wzorzec SmartCourt); przełączenie rysuje kolorowe pasma stref w tle, a oś Y przechodzi z BPM na %HRmax (granice stref w BPM są różne per zawodnik — wspólne pasma są uczciwe tylko na skali względnej); resting jako szare tło plotu (pasmo 0–50% zgniotłoby domenę); wiersz menu nazywa widok docelowy ("HR Zones" ↔ "BPM"), bez checkmarka; preview "Combined · zone bands"

### IOS-00099 Effort Points — points for time in HR zones
    - branch: `dev/IOS-00099/IOS-00099`
    - plan: `PLANS/IOS-00099-effort-points.md`
    - weights (v1): Z1=1 / Z2=2 / Z3=4 / Z4=6 / Z5=6 pts/min (Z5 capped at Z4), resting=0
    - computed on the athlete's device, frozen at workout end; historical data "from now on" (older workouts get no points)
    - CONTRACT: changing weights = bump `currentWeightsVersion` (memory `project_effort_points_weights_version`)

    A: Core in SharedModels — EffortPointsScoring + EffortPointsAccumulator + test target (13 tests)
    B: Personal live — counter in LiveSession (iPhone) + HRMirror (Watch) + Watch summary
    C: GymRoom transport — effortPoints in HRSamplePayload/HRSample (optional, no migration) + tile + ClassAnalytics
    D: Persistence v9 `workoutEffortScoreRecords` + EffortScoreClient + freeze via PendingEffortScore (@Shared) → `.workoutSaved` hook + cleanup on delete
    E: Display stored — workout detail (badge in zones header + tap toggles time↔points), list (next to "Primary zone"), iPhone summary (card + zone-tinted gradient background)
    F: Education — pts/min badge per zone in HeartRateZoneInfoView + entry from Settings (push, like HR formula); view has no own NavigationView (presenter provides it: NavigationStack around the workout sheet, Settings stack on push)
    G: Bugfixes — Max HR in summary (0→real), SummaryView previews (idempotent viewDidAppear), TemplatePicker warning (real binding), zone names Zone 1..5
    H: Review fixes (3-agent pre-commit review) —
       ① atomic EffortScoreClient.save (reuse existing id for hkWorkoutId → duplicate .workoutSaved no longer throws on the UNIQUE index / cross-workout leak); clear pending in the catch too
       ② clear pendingEffortScore on workout Discard (no .workoutSaved fires → would attach to next workout)
       ③ wrap the zone-info sheet in PersonalActivityView in NavigationStack (title regressed after removing the view's own NavigationView)
       ④ unify points unit to localized "pkt" across iPhone/Watch/GymRoom (was mixed "pkt"/"pts", some bare concatenations)
       ⑤ EffortPointsScoring.pointsByZone (largest-remainder) so per-zone rows always sum to the total badge; +2 tests
       ⑥ fix stale "recomputed from HealthKit" doc comments (contradicted the frozen contract) in 4 files
       + removed dead commented print block in DefaultWorkoutZoneAnalyzer; log when an un-consumed pending snapshot is overwritten
    - LiveSession card layout (final): zone name top-right (next to HR), effort points bottom-left, zone description bottom-right
    - iPad class-results screen split out into a separate ticket → IPAD-00095

### IPAD-00095 GymRoom — end-of-class results table + Points tab in history
    - native SwiftUI `Table` ranking all athletes by effort points (sortable column headers, stable medal ranking independent of the current sort)
    - data source: FROZEN per-athlete `ClassAnalytics` persisted by endSession/endAthlete — includes athletes who left mid-class, nothing recomputed
    - stats banner (Athletes / Duration / Calories / Avg HR) above the table — same four cards and definitions as the history detail
    - legacy peers without effort points show "—" instead of 0

    A: ClassResultsFeature + fullScreenCover after End class — presented after analytics are finalized, BEFORE delegate(.classEnded); "Done" resumes the legacy close flow; any fetch failure falls back to it (trainer can never get stuck)
    B: History detail restructured into 3 tabs (Team / Individual / Points) — existing ChartViewMode extended with `.points`; the ranking table reused via shared `ClassResultsTableView` (cover keeps chrome: banner + Done); Points tab bypasses the outer ScrollView (Table scrolls itself); "HR over time" section header removed (picker switches whole tabs now, segments are self-describing)


### IOS-00100 Honest strap data — stale-HR fix + sensor recovery
    - plan: `PLANS/IOS-00100-honest-strap-data.md` (log analysis 2026-07-09: frozen 116 bpm poisoned 39 min of Zone 2 + effort points; strap reconnect was a lottery)
    - root cause: builder's `mostRecentQuantity()` repeats the last value forever after a BLE strap drops out — the app fabricated fresh timestamps for stale values, defeating the accumulator's 5-min gap guard
    - Watch-primary path untouched (two-paths invariant) — sensor travels with the session owner, logs prove it survives 400m run-outs with zero gaps
    - hardware note: no backfill possible from memoryless straps (H7/H9); Polar H10 internal recording = separate future ticket (official SDK integration)

    A: Freshness core — `HKStatistics.mostRecentQuantityDateInterval()` → `WorkoutMetrics.heartRateSampleDate`; LiveSession credits hrBuffer/effort points/session stats ONLY when the sample timestamp moves; real sample dates make the 5-min gap guard actually reachable (+1 scenario test, 16 passing)
    B: Honest UI — `isSensorStale` (>60 s without a real sample, 1 s tick piggybacked on watchTickEffect), greyed HR + heart.slash + "sensor out of range" banner (connection-lost banner pattern); `[Connection] sensor STALE/FRESH` file logs
    C: GymRoom truth — `HRSamplePayload.isSensorStale` (optional, backward-compatible), parent bridge syncs the flag alongside effort points; host skips stale samples in the persistence buffer (honest gap in history) + tile desaturates with heart.slash (peer link alive, no reconnect spinner)
    D: Reconnect experiment (DEBUG flag `holdsStrapConnection`) — app-side parallel connection to HR sensors for the session (hold on standalone start, release on end); on drop the delegate issues a pending `connect()` (no timeout, known-host pattern) — measure whether HK re-association shrinks from minutes to seconds
    E: Log hygiene — `MirroringSendHealth` actor: transition-based send logging (link DOWN / RESTORED + failure count) instead of one NSError dump per beat (~70% of the Watch log was this noise); caller file-spam removed

    Follow-ups (2026-07-11/12 field logs + code review):
    F: Standalone effort-points persist — `SummaryFeature.delegate(.savedWorkoutFound)` → same idempotent `persistEffortScore` (Watch never sends `.workoutSaved` in standalone; frozen scores were silently overwritten by the next session); discard deletes an already-persisted score (review-caught orphan)
    G: BLE diagnostics to the session file — connect/fail/disconnect WITH CBError codes (#6 timeout vs #7 peripheral-initiated), measured reconnect latency, HR-notify STARTED/RESUMED (resolves "strap silent vs HealthKit stalls"); bounds-checked HR payload parse
    H: Double-End guard — reducer flag + `end()` claim-or-bail idempotency (a double tap corrupted the save, `workout: nil`); reset in prepare()/reattach()
    I: GymRoom duplicate athletes — find-or-create inside the write transaction + `athleteCreationInFlight` claim (two quick payloads raced past the record-id check → doubled athlete in results)
    J: Banner hysteresis (stale clears only on a sample measured within the 60 s window) + `@Dependency(\.date.now)` replacing raw `Date()` in LiveSession reducer


### IOS-00101 Exercise catalog — unknown-exercise extraction + versioned re-match
    - problem: 45 sessions collapsed into "Unknown Exercise" (51% "Mixed" in movement balance) — OCR/AI names failed exact-match against ExerciseType aliases; matching runs ONCE at scan time and the result is frozen in the DB, so catalog extensions alone never repair history
    - harvest tool: DEBUG-only "Unrecognized names" card in the Unknown Exercise detail (stays permanently as a radar) — distinct raw names + counts, Copy puts a paste-ready list on the pasteboard
    - contract: EVERY catalog extension (cases or aliases) bumps `ExerciseType.catalogVersion` in the same commit — the versioned re-match replays old `.unknown` data on next launch (logs + plan blobs); same freeze-then-recompute contract as effort-points weights
    - workflow documented in `WorkoutMirrorLive/CLAUDE.md` ("ExerciseType catalog" section): paste the copied list → extend catalog + bump version + golden tests → re-match repairs retroactively

    A: Catalog v2 — 12 existing cases gained missing aliases (bar-facing burpees, hang squat clean, sumo deadlift, seated overhead press…); 16 new cases (wallWalks, vUps, chestToBarPullUps, ghdSitUps, boxStepUps, boxStepOvers, russianTwist, lSit, gluteBridge, handstandShoulderTaps, overheadCarry, bearHugCarry, tricepsExtension, plateRaise, landmineAntiRotation, shoulderToOverhead) with categories + requiresWeight for carries
    B: Shared matcher — public `ExerciseType.matched(fromRawName:)` (Mapper delegates, one source of truth) + `catalogVersion`; golden tests from the 32 harvested field names (SharedModels 20 tests passing)
    C: Re-match — `ExerciseCatalogClient.rematchIfNeeded()` hooked at app start, guarded by stored version (idempotent): unknown logs re-resolved (type + category updated, `unmatchedName` kept as provenance), plan JSON blobs re-encoded through identity-preserving copies (public inits would regenerate exercise UUIDs); logs `[Catalog] rematch v2: X logs, Y plans`
    D: UX + cleanup — exercise-detail history rows show the raw OCR name ("Devil Press · WOD 1"); removed dead April `ExerciseCatalogClient` (duplicate filename → "Multiple commands produce .stringsdata"); StructuredQueries `.update {}` requires `#bind(value)` for plain Swift values (first use in the project)

### IOS-00102 Stationary distance gate + app icon
    - problem: indoor/stationary workouts (boxing, strength, functional, cross training) recorded bogus distance from arm swings and steps between stations — Apple Fitness then promoted it to the workout's headline metric
    - `HKWorkoutActivityType.collectsDistance` (SharedModels) — single source of truth driving both the data-source gate and `locationType` on BOTH workout paths (two-paths invariant honored)

    A: iPhone path — `iPhoneWorkoutSession.makeDataSource` (shared by `prepare()` and crash-recovery `reattach`) disables walking/running + cycling distance collection for stationary types; `WorkoutModeRouter` picks `.indoor` vs `.outdoor` location from the same flag
    B: Watch path — same gate in `WatchWorkoutSessionClient`; stationary configs get `.indoor` so Fitness labels them correctly, distance-based types keep `.unknown` (no reliable GPS fix on session start)
    C: App icon — layered SVG master in `Design/AppIcon/` (background / ring track / ring segments / wordmark) + generated 1024 px AppIcon for both iOS and Watch targets

### IOS-00103 Plan sharing via QR (snapshot copy)
    - goal: user A shares a scanned plan with user B face-to-face — A shows a QR code, B scans it, previews the plan, and adds an independent copy to their own list
    - no accounts / no CKShare: distribution is a self-contained payload (transport-agnostic core), not a backend. Copy semantics, not live sync — B's plan is decoupled from A's
    - scope this ticket: serialization core + QR channel only; file/share-sheet channel and an iCloud "plan library" (box publishes → others pull) are the follow-up steps (see PLANS/ roadmap)
    - versioned payload (`schemaVersion`) freezes the format so an older build refuses a newer plan with a clear "update the app" message instead of a corrupt read

    A: Serialization core (SharedModels) — `SharedPlanPayload` (versioned envelope) + `SharedPlanCodec` (JSON → zlib → base64url); `fitsInQR` byte-budget gate; round-trip / version-guard / malformed tests
    B: Export — `PlanShareClient` encodes + renders the QR image off the main thread; `SharePlanFeature` half-sheet shows the code (GymRoom visual language), too-large and failed states, swipe-to-dismiss
    C: Import — reused `QRScannerView` → decode → read-only preview (shared `WorkoutDetailContent`) → "add to my plans"; scanner remounts to retry after a bad scan; malformed → alert
    D: Snapshot identity — `TrainingSession.withNewIdentity` mints fresh UUIDs at every level (plan + workouts + exercises); imported plan stamped with import date so it sorts to the top; `PlansFeature` is the single writer (shared `saveAndReload`)

### *** App Version 0.2 *** 

### IOS-00104 GymRoom fair points — window-scoped class scoring + athlete recap
    - problem: the leaderboard used each athlete's CUMULATIVE effort points (from the start of their own workout), so someone who trained before the class began entered with a head start and unfairly topped the board
    - decision: the athlete's iPhone computes class points LOCALLY, scoped to the class window (join → leave), independent of transient BLE drops; the iPad only displays. Leaving the room early with a running workout still accrues class points (accepted trade-off)
    - individual vs class points are two projections of ONE source (`EffortPointsAccumulator`): the athlete's own screen/history shows the cumulative total; the class board shows the window-scoped delta since joining
    - part 2 (follow-up): the athlete sees their class participation in personal history — a dedicated recap section fed by a full results payload the iPad broadcasts at class end (place, participant count, no other athletes shown); plus class name/location and a location map

    A: SharedModels — `EffortPointsScoring.points(from:since:)` window-scoped delta relative to a join snapshot; monotonic-delta / parity / empty-origin tests
    B: iPhone — `JoinLiveClass` emits `.delegate(.joinedClass)` on connect/reconnect; `SessionFeature` snapshots `effortPoints.secondsByZone` once on first join, bridge sends the window-scoped delta instead of the cumulative total, snapshot cleared on leave; iPad unchanged
    C: personal history recap — iPad broadcasts each athlete's result at class end (place, participant count, location) per-device over BLE; iPhone links it to the workout and shows a recap section (place N/M, class points, location map) in Activity Details
        - channel: BLE per-device notify (not QR); parked → consumed at workout-save like `pendingEffortScore`
        - stored in its own `ClassParticipation` table (v11), separate from effort score so it shows even for a 0-point class
        - end-workout confirmation alert while still connected to a class (data-loss warning, Stay/Leave)
    (GymRoom class setup — location + weekly recurrence — moved to its own iPad ticket IPAD-00096)

### IPAD-00096 GymRoom results table polish + class scheduling (location + weekly recurrence)
    - results table (Points tab + end-of-class cover) was a bare `Table` with no container: visually inconsistent with the sibling charts and jumped on async load / tab switch
    - class scheduling gains a real address (MapKit autocomplete, coordinates stored for the future recap map) and weekly recurrence, so a trainer can lay out a fixed weekly timetable plus one-off events
    - recurrence is a template + computed date, NOT generated instances: one record per class, the displayed date rolls forward weekly (`nextOccurrence`) — no duplicates, no CloudKit fan-out, never shows a stale past date
    - list reshaped into a weekly grid: fixed Mon–Sun sections (recurring classes by weekday, empty day → "No classes"), one-off classes under an unnamed divider (dated chronologically, undated last)

    A: Results table — history "Points" tab wraps the shared `ClassResultsTableView` in a GroupBox (matches charts, `hidesScrollBackground: true`, `maxHeight: .infinity`); the end-of-class cover keeps the table BARE with its normal background (GroupBox belongs to the history tab-switcher, not the plain summary — user correction)
    B: Model + migration `v10` — `latitude`/`longitude`/`isRecurring` on `GymClassRecord` + `GymClass` + mapping + Draft; additive, CloudKit-safe (old rows decode with NULL coords / `isRecurring` 0)
    C: Address search (MapKit) — `AddressSearchClient` over `MKLocalSearchCompleter` (autocomplete stream) + `MKLocalSearch` resolve; suggestion rows in `ClassCreation`, tap sets address + stores coordinates
    D: Weekly recurrence — `WeeklyRecurrence.nextOccurrence` pure helper in SharedModels (DST-safe, `now` injected, unit-tested) + "Repeat weekly" toggle bound to a base `scheduledAt`
    E: Weekly grid list — fixed Mon–Sun sections with "No classes" placeholder for empty days; one-off classes under an unnamed divider; removed the old dated-group / undated split
    F: Class detail — recurring class shows its NEXT occurrence + "weekly" tag (never the past base date); `now` injected via `@Dependency(\.date)` on appear

### IOS-00105 ActivityDetails refactor — decompose the god-view into child features
    - problem: `ActivityDetailsView` (~950 lines) and its reducer own six unrelated data domains (zones+effort points, performance metrics, route, class recap, HR chart, manual entry) — every change touches one giant file, and cross-domain logic (recap-map gate) is tangled with loading code
    - split by data domain: stateful sections become child features composed via `Scope` (HeartRateZones, PerformanceMetrics, WorkoutRoute, ClassRecap); purely presentational sections (header, energy, avg/max HR, card components) become dumb subviews with no reducer
    - the parent stays a coordinator: destinations, manual-entry flow, and load orchestration — children report `delegate(.didFinishLoading)` upward, the parent holds the recap-map gate (all loads settled + 300 ms → mount map) and the recap↔route mutual exclusion
    - children never see each other; commands go down as plain actions (`load`, `mountMap` — same precedent as `planScore(.fetchScore)`), events come up as delegates
    - small cleanups riding along: temporary debug prints removed, unused card variant deleted, single-location pin switched to the UIKit-backed `StaticPinMapView`

### IOS-00106 Scan flow polish for TF 0.2 — camera capture, structured OCR, honest errors
    - audit before TF 0.2 found the scan flow photo-library-only, with a dead-air idle screen during photo load, an unreachable Foundation Models fallback shipping stale copy, no effect cancellation, work-destroying retry, and undifferentiated English-only API errors
    - OCR migrated to `RecognizeDocumentsRequest` (iOS 26): paragraphs stay together, table rows keep an exercise on one line with its sets/weights — the flat line-join used to detach them before the text reached Claude
    - "Take Photo" uses the system document scanner (`VNDocumentCameraViewController`): edge detection + perspective correction feed OCR its ideal input; single-page by design

    A: Loading state — `selectedPhotoChanged` sets `.loadingPhoto` synchronously (repurposed dead `imageSelected` case); spinner replaces the lingering idle screen while `loadTransferable` hits iCloud
    B: Document camera — `DocumentCameraView` representable + "Take Photo" primary button (hidden when unsupported); scan routes into the same `imageLoaded` pipeline; camera usage description generalized
    C: Dead layer removal — `WorkoutParsingClient(+Strategies)`, `FoundationModelsStrategy` (+FM models), `FoundationModelAvailability` deleted (never injected; `WorkoutExtractionClient.liveValue` instantiates `ClaudeStrategy` directly); unreachable `.unavailable` state + stale "Cloud API coming soon" copy removed; release prints/dumps stripped or DEBUG-gated
    D: Structured OCR — `ScanPlanService` on `RecognizeDocumentsRequest` with pl+en recognition languages + workout custom words; serializes title/paragraphs/tables (cells `|`-joined per row)/lists; DEBUG print of serialized text for device verification
    E: Cancellation — `CancelID` (photoLoad/ocr/parse) on all three effects; in-screen resets cancel in-flight work so a late OCR/parse result can't resurrect abandoned state
    F: Smart retry — `failedStage` tracks which stage failed: parse failure retries only the parse (OCR text kept), OCR failure re-runs OCR from the kept image; back from preview returns to editable text instead of wiping; Start Over available on the failed screen
    G: Typed API errors — 401/403 → `unauthorized`, 429 → `rateLimited`, 5xx → `serverError`, `URLError` → `network` mapped in `ClaudeAPIClient`; feature layer translates to localized actionable messages (HealthHub has no string catalog); env-var era `missingAPIKey` copy fixed
    H: Device-test tuning — `automaticallyDetectLanguage = false` (auto-detection hallucinated Cyrillic/CJK on whiteboard handwriting), document-title dedup in serialization, vocabulary additions (BURPEE, TOES TO BAR, TC, TIME CAP, 1RM); geometric line-merging prototyped and reverted (user preference)
    I: Review hardening (10 verified findings) — `resetToIdle` clears `selectedItem` (same-photo re-pick worked only once), "Edit Text" escape from a parsing failure back to the editor, scanner cancel vs failure distinguished (`ScanResult`), JPEG encoding moved off the main actor, Cancel on the photo-loading spinner, shared `ClaudeAPIError.userMessage` used by ScanPlan AND TrainingSessionEditor alerts, recognition languages intersected with `supportedRecognitionLanguages`; consciously skipped: block-order serialization (needs geometry), confidence filter (API exposes none — Claude filters noise)
    J: Editor UX — tap outside the extracted-text editor dismisses the keyboard (`@FocusState` + `.scrollDismissesKeyboard(.interactively)`, same pattern as SummaryView)
    K: Scan date — the LLM-extracted date is ignored (model hallucinated "2024-01-01" when the photo had none, defeating the today-fallback); scanned plans are dated to the scan moment via `@Dependency(\.date)`, user adjusts consciously in the editor

### IOS-00107 Honest HR surfaces — staleness watchdog, stale visuals, one zone classifier
    - TF 0.2 tester reported a Polar H9 "losing connection" mid-workout; the BLE/data-flow investigation found the iPad trusts the peer to report its own death (`isSensorStale` only arrives inside payloads — a killed app or HealthKit stall leaves the tile looking live forever), the iPhone's stale cues too subtle to notice mid-workout, and the same 70% showing different colors on iPhone vs GymRoom
    - zone classification existed in 8 places across 5 targets with 4 different semantics (boundary inclusive vs exclusive, Int truncation before classifying, and three different answers for HR above estimated maxHR: resting, anaerobic, or sample dropped)
    - the missing release-build strap reconnect (hold experiment is DEBUG-only; HealthKit's internal retry took 3-39 min in the field) is confirmed and deferred to a follow-up ticket

    A: iPad sample-age watchdog — per-tile `lastSampleAt` (host clock, outside `AthleteTile` so per-sample timestamps don't re-animate the grid); a 5 s sweep marks `.live` tiles stale after 30 s of total payload silence (payloads flow every 1-5 s even when the strap is stale, so silence means the peer is gone); next payload self-heals the flag; review hardening: handshake seeds the timestamp (a peer that dies before its first payload still gets flagged) and reconnect refreshes it (no false stale flash right after a visible reconnect); accepted limitation: a peer dead in `.loading` keeps its spinner (already reads as "not live")
    B: iPhone stale visual parity — `LiveSessionView` desaturates the whole screen (0.35, zone gradient included) when `isSensorStale`, mirroring the GymRoom tile treatment; previously only the small heart icon and bpm number greyed out, invisible at arm's length; twin previews (same state, flag flipped) document the before/after; `sensorStaleThreshold` lowered 60 s → 15 s after the strap field test (a minute of a frozen value read as lying; known flicker risk at rest documented in code — fallback 30-45 s)
    C: Shared zone classifier — `HeartRateZone.zone(forFraction:)` + `zone(bpm:maxHR:)` overload owning the maxHR guard (half-open lower-inclusive bounds, supra-max stays Zone 5) replace all 8 ad-hoc lookups; iPad classifies the raw fraction instead of the truncated percent (fixes the 70.x band showing green on the wall vs yellow on the phone), iPhone/Watch no longer show a grey "resting" screen when real HR exceeds the formula-estimated max, class analytics stop dropping supra-max seconds, chart clamp workarounds removed; intentional degenerate-case change: maxHR ≤ 0 now degrades to resting/gray everywhere (previously fake all-Zone-5 via inf fallback in the HealthHub analyzer and clamped-red history bars); `percentageRange` demoted to display-only; golden boundary tests in SharedModels; effort-points weights untouched (no `currentWeightsVersion` bump — contract covers `pointsPerMinute` only)

### IOS-00109 Watch summary vs next workout — stale post-workout state no longer swallows a new start
    - field report: ending a Watch workout leaves the mini-summary on the wrist; starting the next workout from iPhone before tapping Done broke the session — the Watch guard treated "summary still visible" as "workout active", silently ignored the start (no new HKWorkoutSession, no mirroring, iPhone stuck waiting) while the WC fallback overwrote the dead summary's elapsed/maxHR with the new workout's values
    - fix lives entirely on the Watch (`AppFeatureAW`); iPhone-standalone stays untouched by design — the restart trigger is the `startWatchApp` configuration path, which fires only for watch-primary starts

    A: Auto-dismiss stale summary — a new workout configuration arriving over a presented summary tears the old state down and starts fresh (the old workout is already saved; identical to tapping Done a moment earlier); a start arriving while the previous session is still saving is parked (`pendingActivityType`) and executed on `savedSummaryLoaded`, once HealthKit has fully closed the old session (no "already active" rejection)
    B: Post-workout event gating — `isPostWorkout` (saving overlay or summary visible) stops live-workout events (`workoutStarted` param sync, countdown, pause/resume, ticks, maxHR) from mutating the finished-workout screen; in standalone the summary now stays intact and the Watch never starts its own session

### IOS-00110 Device picker UX — three labeled HR-source tiles instead of the "Watch/iPhone" trap
    - TF tester with a Garmin tapped the generic "Watch" icon expecting his own watch: the app silently waited for an Apple Watch and the workout ran with no HR data and no explanation
    - only two session modes exist underneath (watch-primary vs iPhone-standalone with any BLE HR sensor) — the third tile is a guidance-level distinction, both sensor tiles route to the same standalone path
    - deferred to a follow-up: greying out the Apple Watch tile when none is paired, and a "searching for sensor / detected" guidance panel on the other-device path

    A: Three tiles — "Apple Watch" / "HR belt" / "Other HR device" (pl: Pas HR / Inny czujnik HR); `DeviceOption` gains `hrBelt` and drops presentation props (icons + localized titles move to `DeviceView`, the enum stays a pure domain value)
    B: Custom HR-belt glyph — `HRBeltIcon` drawn in SwiftUI to SF-symbol style (outlined band filled at 20% tint, square sensor pod, white heart), iterated visually with the user through 4 mockup rounds; inherits `foregroundStyle` so the picker's selection tinting works unchanged
    C: Broadcast reminder alert — picking "Other HR device" first shows an alert telling the user to enable HR broadcasting (Garmin "Broadcast Heart Rate" / Polar HR sharing) with OK proceeding and Cancel leaving nothing selected; selection truth now flows only through the child's `.select` (the parent no longer stores the choice on raw tap), which also fixed the flow switch missing the new `hrBelt` case

### IOS-00111 Firebase Crashlytics — release-only crash visibility before 1.0
    - shipping to TestFlight without crash reporting means a tester crash is only ever a vague "the app closed itself"; the goal is symbolicated crash reports from real devices before the 1.0 push
    - Crashlytics only, Analytics disabled at the Firebase project level — no behavioural events and no App Store tracking-consent surface; health data (HealthKit) must never reach breadcrumb logs
    - activation is gated by the presence of `GoogleService-Info.plist`, which ships in the release build only (bundle `ss.lf.WorkoutMirrorLive`, project `myfitnessjournal-e8d43`); dev builds have no plist so Firebase stays dormant and the on-device file-logging path is untouched
    - SDK dependency and init code are identical on both branches (dormant on develop) so merges never conflict — only the plist is release-only, documented alongside the account/signing split

### relase-firebase
    A [develop → merged to release]: Crashlytics SDK + dSYM upload — `FirebaseCrashlytics` SPM product added to the iPhone app target only (no Analytics, no Watch/widget); an "Upload Crashlytics dSYMs" run-script build phase (dSYM + Info.plist input files) so release traces symbolicate instead of showing raw addresses
    B [develop → merged to release]: Guarded init — `FirebaseApp.configure()` as the first line of `didFinishLaunchingWithOptions`, wrapped in a `Bundle.main.url(forResource: "GoogleService-Info")` check so it no-ops without the plist; registers the crash handler before the launch `Task`s so startup crashes are caught
    C [done on `release` only]: Release plist — `GoogleService-Info.plist` (Analytics off) added on the release branch only via the file-system-synchronized `WorkoutMirrorLive` group (auto-bundled, no pbxproj entry), target membership limited to WorkoutMirrorLive; must not migrate to develop on back-merge
    - note: the develop → release merge fast-forwarded and dragged Sebastian's signing config onto release; restored to Łukasz (`lf`) in a follow-up commit (team, bundle IDs, App Group) — expected footgun of the branch-based signing split
    - verification (PENDING): release build on device with debugger detached, forced `fatalError` test crash, relaunch, report appears symbolicated in the Firebase console; App Store Connect privacy label declares Crash Data / Diagnostics

### IOS-00112 IOS-00112 Sensor diagnostics — forward BLE strap disconnect reason + watch-link state to GymRoom log
    A: SharedModels — add SensorDisconnectReason + disconnect/watchLink fields to HRSamplePayload
    B:HealthHub — multicast HR-strap connection-events stream with CoreBluetooth disconnect reason
    C: WorkoutMirrorLive — forward strap disconnect reason + watch-link state into GymRoom payload
    D: GymRoom — log sensor stale cause and watch link lost/restored per athlete

### IOS-00113 Standalone HR banner — reason-aware messaging + promote strap hold to release
    - follow-up to the strap-reconnect deferral logged earlier: the app-side strap hold was DEBUG-only, so release/TestFlight got neither the fast pending-reconnect nor the disconnect-reason signal; field logs confirmed the hold does not disturb HealthKit HR delivery (the two BLE connections multiplex one physical link), clearing it for release
    - the standalone "out of range" banner was driven solely by a 15 s HealthKit sample-freshness watchdog, which misfired at rest (a healthy strap delivers only a few samples per minute) and could only ever read "out of range" — never the real cause
    - design: HealthKit sample-freshness stays the show/hide trigger (truth about live data), the CoreBluetooth disconnect reason only colours the message — avoids a false banner when CB drops while HealthKit HR keeps flowing (observed in the field logs)
    - all on-device file logging stays DEBUG-only (WorkoutFileLogger no-ops in release); the banner reason travels the event stream, not the log, so TestFlight builds write nothing
    - deferred/unverified: the poor-contact path (strap BLE-connected but no fresh reading) was not reproduced — the test strap always fully disconnected instead

    A: Promote strap hold to release — drop the DEBUG gate on holdsStrapConnection
    B: Raise sensor-stale threshold (15 → 35 s) to stop the banner misfiring at rest
    C: Forward the CoreBluetooth disconnect reason into the standalone live session (SessionFeature → LiveSession subscription + state)
    D: Reason-aware stale banner — out of range / device off / poor contact, with English localization

### IOS-00114 AirPods as an HR source in the device picker
    - AirPods already work as an HR source via the "Other HR device" tile, but the tile's guidance (Garmin/Polar broadcast reminder) and iconography do not match — testers can't tell AirPods are supported
    - AirPods never surface in the BLE scan (they don't advertise the `0x180D` Heart Rate service); HR arrives through HealthKit's `HKLiveWorkoutDataSource` on the iPhone-standalone path, so the tile must commit the choice like `.iphone`/`.hrBelt` and never open the Bluetooth scan
    - the new tile is presentation-only: `DeviceOption.airPods` behaves identically to `.iphone` underneath (iPhone-standalone session, HealthKit HR), differing solely in icon and title — no new session mode, no BLE plumbing
    - the picker grows from three visible tiles to four (`.mirror` still filtered) — verify the row fits on the narrowest supported screen (iPhone SE)
    - HR is an AirPods Pro 3 (2025) feature only — instead of unreliable pre-workout detection (no public API to confirm the model or HR capability before a session), a tap shows a reminder alert (Pro 3, both buds worn, paired) mirroring the existing "Other HR device" broadcast reminder

    A: SharedModels — add `DeviceOption.airPods` case (guidance-only distinction, standalone underneath)
    B: Configuration — AirPods tile in `DeviceView` (icon `airpods.pro` + "AirPods" title)
    C: Configuration — route `.airPods` selection to the activity picker (no BLE scan)
    D: Session — treat `.airPods` as an iPhone-standalone HR source in the lifecycle mode pick
    E: Configuration — AirPods Pro 3 reminder alert on tap (worn & paired, HR only during workout); generalize the reminder alert's confirm action to carry the picked option so `.iphone` and `.airPods` share one path

### IOS-00115 Live BLE connection state — picker status refreshes without leaving the screen
    - the pre-workout picker's HR-connection status (`isHeartRateConnected`) was set once at `viewDidAppear` via a one-shot `checkConnectedDevicesFirst()`; a strap connected from the Bluetooth sheet updated the child's state but never the parent's, so "connected" only appeared after leaving and re-entering the screen
    - fix is a live signal, not a poll: a multicast presence stream in HealthHub fed by the CoreBluetooth connect/disconnect delegate callbacks, mirroring the existing `hrSensorConnectionEvents` multicast (stored single-stream would go silent for a second subscriber after a TCA effect restart / view remount)
    - the stream is NOT limited to held peripherals (unlike `hrSensorConnectionEvents`), so it also reflects connections made from the picker's own scan sheet; both the parent picker and the scan sheet subscribe (multicast handles multiple subscribers)
    - removes the fixed `Task.sleep(for: .seconds(3))` in the scan sheet's connect/disconnect handlers — the list now refreshes on the real CoreBluetooth event instead of after an arbitrary delay
    - deferred: "detected" badge on the device tiles (strap live, Watch = paired only — off-wrist trap, AirPods no detection) — the IOS-00110 follow-up, needs UI + localization

    A: HealthHub — multicast HR-sensor presence stream from CoreBluetooth connect/disconnect callbacks
    B: BluetoothClient — expose `connectedHRSensorPresence` stream
    C: ConfigurationFeature — subscribe live, keep the one-shot check only as the initial value
    D: BluetoothFeature — react to the stream, drop the 3 s sleep poll on connect/disconnect
    E (deferred): device picker "detected" badge

### IOS-00116 deleted

### IOS-00117 Summary redesign — dark skin, inline results, portable feature (full rebuild)
    - ground-up rebuild of the post-workout Summary screen 1:1 with the approved mockup (artifact ec9e4079); the earlier IOS-00116 attempt was abandoned after losing orientation in the code — this restart carries its lessons as inputs (dark skin is part of the spec, inline editing only, mm:ss picker, no @State, ForEach-identity observation trap)
    - the mockup skin is part of the design, not just layout: tokens in `SummaryTheme` (near-black background, dark cards, mint accent); the whole-screen accent follows the dominant HR zone (mint fallback, never `.accentColor` — white in dark mode)
    - the "Wyniki" section is a portable feature (`WorkoutResultsFeature`): embedded editable in Summary and read-only in Activity Details, so both render results from one source; result cards are feature views (`ResultCardView` bound to a per-WOD element store), reading fields via dynamic member so fine-grained observation fires on in-place mutations (a value-based card + whole-`store.state` read renders once then goes dead)
    - results are entered fully inline (no sheets): card state machine (empty → editing → entered) with drafts living beside the typed result so switching completed/DNF never loses data; entry matrix per WOD type (For Time mm:ss picker capped by time cap, AMRAP/DNF rounds+reps tiles, Strength set table, EMOM/Tabata confirm-only); the typed `WodScoreResult` is built only on "Gotowe"
    - the same result cards render on Activity Details themed native (matching the app's `styledGroupBox` cards) vs dark on Summary, resolved through a `SummaryPalette` environment value
    - zero SQL change (`WodScoreResult` stays a Codable blob); DNF persists as `.amrap(rounds, extraReps)` = completed work, re-derived as time-cap by heuristic on read

    A: Data — forward full `secondsByZone` + user max HR into `SummaryFeature`; reconstruct zones in manual entry from the persisted score, falling back to classifying the raw HR buffer
    B: Skin — `SummaryTheme` tokens + `summaryCard()`; `SummaryPalette` theming (dark Summary / native Activity Details) via environment
    C: Frame — HeroCard, MetricTile grid, shared HeartRateZonesSection (zones + minute chart, user-maxHR bar colors), reveal-on-scroll SaveWorkoutButton, Discard to top bar
    D: Results feature — portable `WorkoutResultsFeature` + `WODScoringFeature` card state machine (drafts beside result; rules R-a soft cap hint / R-b status keeps drafts / R-c empty edit clears)
    E: Results components — `ResultCardView` (feature view) + leaf components (ScoreLine, StatusControl, ResultCardHeader, DNFFields, SetTable, ExerciseList, NoteRow, TimePickerField, CardActionButton, InlineResultEditor)
    F: Summary integration — wire `WorkoutResultsView`, delete the legacy results section and the in-Summary SetInput sheet
    G: Activity Details — render plan results as read-only ResultCards (native skin), keep the "fill results" pending hint and the edit-window flow through Summary manual entry

    Remaining follow-ups:
    - fractional weight (e.g. 8.5) not enterable in the set table / exercise fields — the numeric binding reformats per keystroke; needs a draft string committed on end-edit
    - EMOM/Tabata lose their ✓ when reopened from History (card init maps `.completed` → empty phase)
    - native-skin leaf tail: a few `Color.white.opacity(...)` inner fills still assume a dark background — move to `theme.*`
    - read-only For Time+cap in History shows "—" instead of the cap time (the `.readOnly` factory drops `capMinutes`)
    - presentation hygiene from field logs: two full-screen covers swapped in one transaction in `PlansFeature` ("not in window hierarchy"), an empty `ToolbarItem`, `preferredColorScheme` mounted mid-cover
    - delete the now-orphaned `SetInput*` files; review new Polish localization keys in the String Catalog

### IOS-00118 Summary polish + plan-scan classification + Tabata per-round scoring
    - builds on the IOS-00117 Summary rebuild; on-device testing (scanning a real 5-block plan: Strength / For Time+cap / AMRAP / EMOM / Tabata) surfaced UI refinements + two AI/mapping gaps
    - the results section is a canonical TCA collection: each row is a feature view (`ResultCardView` / `InlineResultEditor` as `@ViewAction` bound to the per-WOD element store), reading fields via dynamic member — the earlier value-based card + `Handlers` closures + row-wrapper observation hack are gone (a whole-`store.state` read only observes identity, so in-place mutations never re-rendered)
    - `.tabata` existed in the model + UI but was an orphan in the scan pipeline; classification now flows through `ExerciseWorkoutType.aliases` (one source of truth) so a new format never silently falls through to For Time again
    - Tabata scoring = per-round reps (variable per round), headline = total; reuses the `sets` model as round rows, zero SQL change

    A: On-device UI refinements
        - canonical feature-view rows (ResultCardView/InlineResultEditor bound to the element store); dropped Handlers + row-wrapper observation hack
        - `wasScored` disambiguates `.completed` (fresh vs confirmed EMOM/Tabata) so a saved EMOM/Tabata keeps its ✓ when reopened from History
        - DNF heuristic fixed: `.amrap` is a time-cap DNF only when `wodType == .forTime`; a genuine AMRAP is no longer painted amber "TIME CAP"
        - EMOM/Tabata route through the inline editor (per-exercise fields) instead of a confirm-only shortcut
        - per-exercise fields: hide the kg column for bodyweight moves (`ExerciseType.requiresWeight`); clean numeric value + unit label ("10 reps", "20 cal", "30 kg"), no "x" in the input; storage keeps the `compactString` format
        - uniform zone-colored background wash (was a top radial glow lighting cards unevenly); HeroCard flattened to `summaryCard()`
        - metrics grid: Effort Points always shown (0 / —, yellow bolt per mockup); Time tile dropped (duration lives in the hero)
        - SaveWorkoutButton reveals as a floating glass bar via a bottom sentinel (`onScrollVisibilityChange`), Discard moved to the top bar

    B: Plan scan — Tabata classification + rounds ("Tabata 8 rounds" was coming in as For Time, 4-min cap, no rounds)
        - `ExerciseWorkoutType.matching(_:)` resolves the format via case `aliases`; the mapper no longer hardcodes `contains("AMRAP")`
        - robust round-count parse (first integer in "8 rounds" / "Tabata 8"), only for round-based formats (AMRAP/EMOM keep rounds nil — their number is the cap); dashed rep schemes skipped
        - timer-required formats fall back to `defaultTimeCapMinutes`; For Time stays uncapped
        - Claude prompt/schema: `tabata` format example + "Tabata N" rule

    C: Plan scan — activity classification (Hyrox → functional, endurance)
        - `WorkoutActivityType` + `functional` and `endurance` (title / icon / hkType / reverse `init?`); fixed `init?(hkType:)` which never mapped `.functionalStrengthTraining` back
        - `endurance` → HealthKit `.highIntensityIntervalTraining` (HK has no native endurance type — deliberate lossy mapping); styled in the `HKWorkoutActivityType` extension (pink, "Endurance", HIIT icon) so History isn't "Other"
        - Claude prompt: Hyrox / functional-station races → `functional`; long or interval aerobic work → `endurance`

    D: Tabata scoring — total reps per exercise
        - decision: one total-reps field per movement (not per round — rounds × exercises exploded the field count, e.g. 8×2 = 16); headline = sum
        - Tabata routes through the shared single-field path (`sets == nil` → `simpleExerciseRow`); reps field starts empty (the plan holds an interval, not a total), weight prefilled only for weighted moves
        - `doneTapped` sums each exercise's `actualReps` → `.forReps(total)`; entered card shows the ladder + "WYNIK · Tabata | N reps · łącznie"; `derivedWodType` maps `.forReps` → `.tabata` for History read-back
        - card header cap chip surfaces format + rounds: "Tabata · N rund" (and "EMOM N min" / "AMRAP N min"); the per-round `SetTable` params were reverted (no consumer)

    E: Result-entry input UX
        - numeric keyboards (`.numberPad` / `.decimalPad`) gained a keyboard-toolbar "Gotowe" button (global `resignFirstResponder`, no view state) — previously no way to dismiss
        - single-field rows align in fixed columns: the weight slot always reserves its width (blank for bodyweight) and the unit label is fixed-width, so the reps field sits in one vertical lane regardless of whether the move loads a bar

    Remaining follow-ups:
    - fractional weight (8.5) not enterable in the set table / exercise fields — the numeric binding reformats per keystroke; needs a draft string committed on end-edit
    - native card skin only approximates `styledGroupBox` (flat fill, radius 22) vs the surrounding banners (translucent gradient, radius 24); a few `Color.white.opacity(...)` inner fills still assume a dark background
    - saveWorkoutButton placement polish (sits at the very bottom edge)
    - benign TCA warning: a TextField binding fires `updateExerciseReps` as the Summary cover dismisses (action reaches the `ifLet` after destination is nil) — no data loss
    - presentation hygiene from field logs: two full-screen covers swapped in one transaction in `PlansFeature` ("not in window hierarchy"), an empty `ToolbarItem`, `preferredColorScheme` mounted mid-cover
    - delete the now-orphaned `SetInput*` files; review new Polish localization keys (reps / rund / okr. / Endurance)

### IPAD-00097 GymRoom end-flow — finalizing state removes "Start Class" flash
    - branch: `dev/IPAD-00097/IPAD-00097`
    - ending a class flips `isLive=false` synchronously, but the results cover only presents after the async finalize chain (buffer flush, endSession, recap send, 1 s BLE grace, stopAdvertising) — for ≥1 s the view fell back to the idle "Start Class" screen, flashing between the class and the summary
    - added a dedicated finalizing state so the view shows a "Kończenie zajęć…" spinner during finalization instead of dropping to idle; cleared once the results cover is presented
    - visual-only: results, recap and analytics were always computed correctly

    A: `isFinalizing` flag on `LiveClassFeature.State` — set on End-confirmed (alongside `isLive=false`), stays true BEHIND the results cover (clearing it in `.resultsReady` flashed the idle screen during the cover's present animation) and is torn down with the feature on `.classEnded`; `LiveClassView` gains an `else if isFinalizing { finalizingView }` branch (ProgressView + localized label)

    Noticed (separate follow-up): the end handler uses a raw `Date()` instead of `@Dependency(\.date.now)` — controlled-deps hygiene, not addressed here

### IOS-00120 Strap HR fallback — HealthKit zombie-stall recovery (iPhone standalone)
    - branch: `rls/IOS-00120/IOS-00120` (off `release`; cherry-pick to `develop`, never merge — the branch carries lf signing)
    - field incident (30.07 logs): mid-workout HealthKit silently stopped delivering strap HR for ~13 min while the strap kept sending — frozen HR on screen, grey iPad tile, effort points stalled; the athlete had to restart the workout, which fixed it instantly
    - root cause: iOS 26 HealthKit-managed sensor collection stalls with no disconnect callback and no recovery API (Apple's only guidance: hide the metric); a spike disproved the "app-saved samples" route — the live builder ignores `HKQuantitySample(.heartRate)` written by the app
    - fix: the app's own parallel GATT subscription (the IOS-00100-D hold) is promoted from diagnostics to a fallback HR source — when the builder's sample date stalls >35 s AND a strap reading is fresh (<10 s), the metrics broadcast substitutes the live strap value at the stream source, so ALL consumers (live UI, effort points, GymRoom payload → iPad tile) recover transparently; hands back to HealthKit on the first fresh builder sample
    - verified in a 3-phase field test (31.07): strap out of range → honest grey + full recovery on both iPhone and iPad; phone out of iPad range → tile suspended/reconnected every time; simulated HK stall → live climbing HR on screen and an iPad tile that never greyed; bonus: the fallback also bridges the HK re-association gap for ~2 s after every strap reconnect
    - limitation (deliberate): during a real stall the Health archive still has an HR gap and avg HR is builder-computed — live path only; archive backfill would be a separate ticket

### IOS-00121 GymRoom graceful leave — reliable goodbye so the tile drops instantly
    - branch: `rls/IOS-00121/IOS-00121` (off `release`, rides with 0.5 (2); cherry-pick to `develop`)
    - field observation (31.07): ending a workout mid-class left the athlete's iPad tile spinning in the reconnect state until class end — the host logged `suspended (grace period)` instead of a graceful leave
    - the graceful-leave design exists end-to-end (peer sends an `endOfClass` goodbye, host skips the grace period and removes the tile immediately) — but the goodbye went out as a single write-without-response ~300 ms before the link teardown and was silently lost, so the host fell back to the DELIBERATE 5-minute grace (accidental-drop insurance: bathroom break, weak BLE between room zones)
    - fix (peer/iPhone side only, host unchanged): the goodbye — and only the goodbye — is written `.withResponse` and the send suspends until the host's ACK arrives (1 s timeout, so a dead iPad never blocks the exit); the link teardown starts only after confirmed delivery; both exit paths covered (manual Leave + workout end); the workout end itself never waits on the iPad
    - file logs added around the goodbye lifecycle (`sent → ACK` / `write FAILED` / `SKIPPED — not connected`) — field logs now show whether a spinning tile was a lost goodbye or a genuine drop
    - note: mixed-build classes still degrade to the 5-min grace for athletes on older app versions — host-side behavior is unchanged by design

### IOS-00122 Mobility category — rehab/mobility plans stop masquerading as strength
    - problem: rehab plans (stretching, isometrics, activation) had no domain representation in any of the three enums — the LLM scan forced them into "strength", Summary demanded a reps×kg set table for 30-second stretches, and analytics dumped every move into "Unknown Exercise"/Mixed
    A: Catalog v3 — 21 mobility/rehab cases (rehab-plan set: cat-cow, dead bug, bird dog, child's pose…; thoracic set: open book, thread the needle…; canonical stretches: pigeon, couch, 90/90, WGS, pass-throughs, downward dog) with EN+PL aliases, new `MovementCategory.mobility` (mint), catalogVersion 4 (v3 = new cases; v4 = paraphrase aliases harvested from the first on-device scan — the device had already consumed the v3 re-match) + golden tests; versioned re-match repairs history
    B: `ExerciseWorkoutType.mobility` — MOBILITY badge, confirmation-only logging in Summary (no kg table, ✓ pill once entered), score = `.completed`
    C: Scan classification — `SectionType.mobility` + Claude prompt rules (set-scheme notation alone ≠ strength; cooldown only for closing notes; heat packs are not exercises), mapper keeps mobility exercises as a full workout section (warmup/cooldown mapping would drop them as free text); workout-type if-chain refactored to exhaustive switch (a future SectionType case = compile error, not a silent AMRAP); mobility ignores the `rounds` format hint
    E: Set-scheme presentation — plan preview (WorkoutDetailContent, shared by scan preview + plan detail) renders plannedSets as explicit "Seria N" rows with the cue note below (scheme line stripped from `info`); Summary mobility cards log per-set rows via SetTable with a new `showsWeight: false` variant (kg column dropped, reps-only), entered ladder shows ✓ for set-based rows; strength paths untouched (default parameter)
    F: Exercise editor — "Sets" becomes a Target TYPE (Reps | Calories | … | Sets), not a separate section: picking Sets swaps the value row for a set-count stepper + per-set reps steppers (single source of truth — no more Reps living in two places); UI-only `ExerciseTargetType.sets` routes to `plannedSets` (data model unchanged), value carries over on reps ⇄ sets switches, per-set scanned weight suggestion survives reps edits; the hidden save-time `PlannedSet.parse` of the Notes text is removed — Notes is a plain note now
    - known limitation: `WorkoutSessionResult` doesn't persist wodType — historical mobility results derive as For Time via `derivedWodType`; proper fix = persist the type in the result (backlog)
    - decision: "Prone Weight Transfer" / "Oblique Isometric Hold" stay `.unknown` until the Unrecognized-names radar confirms recurrence (candidate for v4)
    - INCIDENT (03.08): device DB wiped (likely app reinstall; DEBUG also runs `eraseDatabaseOnSchemaChange`) — all July plans/set logs/WOD scores/effort points lost, only HealthKit workout envelopes survived; CloudKit could not restore because `CloudKitSyncable` is an intent-only "furtka" and `SyncEngine` was never wired (`bootstrapDatabase()` = plain local DB); CLAUDE.md corrected to stop overstating sync
    - BACKLOG (raised by the incident): (1) IOS-00071-iCloud — wire the actual SyncEngine, priority up; (2) cheap stopgap: DEBUG export-DB-to-Files button and/or limit `eraseDatabaseOnSchemaChange` to the simulator so a physical dev device keeps real training data
    - follow-up fixes (04.08, field-tested WOD): catalog v5 adds the missing plain `squatClean` (bare "clean" had NO case — only power/hang variants — so it fell to `.unknown` and lost its kg field); flipping status to "Nieukończony" now opens the rounds picker immediately (was: status set, editor still hidden behind "Wpisz wyniki"); entered reps show on the entered card ("54 reps · 60 kg" / "54 reps") instead of being swallowed by the kg value or a bare ✓ — leading-digit parsing also revives the dormant DNF partial row ("54x" never parsed as Int)

### IOS-00123 Send unrecognized names to developer — dev + TestFlight catalog harvest
    - branch: `dev/IOS-00123/IOS-00123`
    - problem: the "Unrecognized names" radar was `#if DEBUG`-only, so TestFlight testers — the richest source of catalog gaps — had no way to report unmatched exercise names short of screenshots
    - the radar card leaves `#if DEBUG` and gets localized ("Nierozpoznane nazwy"); the Copy button stays DEBUG-only
    - red paperplane button in the Unknown-Exercise toolbar (shown only when unmatched names exist) → consent AlertState (Anuluj/Wyślij — states that a .txt with names + occurrence counts and NO workout data leaves the device)
    - on confirm the reducer writes `unrecognized-exercises.txt` to tmp and presents a `UIActivityViewController` share sheet (Mail/Messages/AirDrop — no backend required)
    - report header carries app version + build + `catalogVersion`, so every harvest is attributable to a concrete catalog state
    - note: the card is visible in ALL Release builds (TF is indistinguishable at compile time); runtime `sandboxReceipt` check is the future gate if App Store should not see it

### IOS-00124 Localization keys — migrate Polish literals to English source keys
    - branch: `dev/IOS-00124/IOS-00124`
    - problem: the catalog's `sourceLanguage` is en, but newer features (Summary, HR-sensor messages, plan QR sharing, GymRoom, IOS-00123) used POLISH literals as keys — the key doubles as the universal fallback, so Polish leaked into every non-PL locale and the codebase grepped in two languages
    - code sweep: ~110 Polish literals replaced with English keys across 39 files (app + Watch + GymRoom), exact-quoted needles (collision-free by construction), comment lines guarded; a second sweep caught keys the audit missed because they already had `pl` entries (delete/discard alerts, PersonSettings, TemplatePicker, HR formula screen)
    - non-localized `String` params got wrapped on the way: `unit:` (MetricTile pts), `title:` (SlideAction "Slide to unlock", ring tiles "Exercise") — plain swap would have shown English in the Polish UI
    - catalog transform: 88 keys moved (EN key created, Polish text becomes the `pl` value) or merged into existing EN twins (`Seria %lld` → `Set %lld`, `Nierozpoznane nazwy` → `Unrecognized names`, `Usuń` → `Delete`…); 11 dead keys deleted outright (old scan-preview era + junk `""`/`rund`)
    - end state: 0 Polish keys and 0 missing-pl entries in all three catalogs (only the dev-only AnimationTest playground keeps 2 Polish literals, deliberately)
    - verification: grep sweeps confirm no Polish literal remains in non-preview code; every JSON validated after each write; Xcode build will re-extract and confirm key alignment
    - package sweep (follow-up, same branch): the first pass skipped SPM sources — found and migrated Polish plain-`String` returns in `HealthMetricType` (4 metric descriptions + the "hours" unit that surfaced the gap; `missingDataMessage` also gained the missing `bundle: .module`, without which its SharedModels translations never loaded), `HRFormulaType+Display` (formula text/audience/descriptions ×5) and `BluetoothStatus` (labelText/title/description/buttonTitle ×6) — HealthHub has no string catalog, so its strings localize via `String(localized:)` against the app bundle with keys added to the WML catalog (+37) and SharedModels (+4)

### IOS-00125 Per-activity live tiles — cycling, running, treadmill
    - branch: `dev/IOS-00124/IOS-00124` (continuation; user assigns final branch/commits)
    * A: Cycling live tile + ride data pipeline
        - live session tile for `.cycling` (hero km/h, distance in header, swipeable pages: avg/max speed + rolling last-5km/last-km), stopwatch takes over the slot when visible; plain view + page state in `LiveSessionFeature` (no child reducer)
        - `WorkoutMetrics` gained optional SI ride fields (distance, current/avg/max/rolling speeds) — Codable back-compat across Watch↔iPhone version skew
        - shared ride engine in SharedModels (HealthHub is iOS-only, Watch links SharedModels): `RideMetricsAccumulator` (pure rolling-window math on an active-time axis — pause time excised) + `WorkoutRouteRecorder` (CLLocationManager → multicast stream + silent `HKWorkoutRouteBuilder` capture; accuracy filter ≤ 50 m)
        - both engines integrated: iPhone (`iPhoneWorkoutSession` — GPS task, distance case in `didCollectDataOf`, `finishRoute` after save, crash-recovery re-arm) and Watch (`WatchWorkoutSessionManager` — ride fields ride along the HR payload, `locationType .unknown → .outdoor`, route finished in both end paths); zero Watch UI changes
        - pause is a real pause everywhere: recorder drops fixes, accumulator freezes its time axis — hooked on session-state delegate so Live-Activity/remote pauses count too
        - fixes en route: `workoutRoute` was read-only in HK authorization (route writes silently failed — added to shareTypes); CoreLocation background-mode assert on Watch (UIBackgroundModes empty → added `location` + capability-gated `allowsBackgroundLocationUpdates`); location permission strings + background modes in both Info.plists
        - pending: field test on an actual ride (distance drift indoors = GPS noise, expected)
    * B: Running + treadmill live tiles and the indoor-running activity
        - new `WorkoutType.indoorRunning` (Treadmill/Bieżnia, `.running` + `.indoor` — HK has no treadmill type) with `isOutdoor`/`sessionLocationType` splitting "collects distance" from "uses GPS"
        - `locationType` flows end-to-end instead of being recomputed: picker → SessionClient/TrainingManager (was hardcoded `.outdoor` for every Watch start) → Watch via the startWatchApp configuration (`WorkoutConfigurationStream.Payload`); WC fallback path keeps the legacy heuristic
        - GPS/route gated on `.outdoor` in both engines — treadmill keeps the accumulator (pace from HealthKit distance deltas) but records no route and never asks for location
        - `RunningTileView` (outdoor: hero pace min/km, avg/last-km + rolling-5km/best-pace pages) and single-page `TreadmillTileView`; shared `PaceFormatter` ("—" below walking speed and for fields the source cannot measure — data-driven device adaptation, no mode plumbing)
        - no start gate for treadmill without Watch/strap (user decision — Apple Fitness blocks it, we allow with "—" placeholders)
    * C: Route drill-in (Activity Details)
        - the dead "Route" tile chevron (`// TODO: - destination RoutDetails`) now pushes `RouteDetailsView`: full interactive map (polyline + start/finish markers, no ScrollView — sidesteps the iOS 26 Map hang) + 2×2 stat tiles: distance, duration, average and best speed/pace (pace for running, km/h otherwise)
        - stats derived on the fly ("derive, don't persist"): distance/duration from `HKWorkout`, max speed from the route's `CLLocation` samples — works retroactively for any workout with a route, including ones recorded by other apps
        - `WorkoutRouteFeature` keeps full `[CLLocation]` instead of bare coordinates (drill-in needs per-fix speeds); navigation via `@Presents` + `navigationDestination(item:)`
        - follow-ups (same screen): stats above the map; scrubbable per-minute speed chart + elevation profile (shared scrub selection highlights the point on the map, Apple Fitness-style); zone-colored route polylines + speed bars from HK HR samples (two-pointer time alignment, legend of zones present); axis units in card headers; activity icon per workout type
    * D: Running dynamics cards (route drill-in)
        - `RunningDynamicsLoader` (HealthHub): power / stride length / vertical oscillation / ground contact time from Watch-recorded HK statistics + cadence from workout steps — all optional, "derive don't persist", retroactive for any Watch run (watchOS collects these itself during any running session; we only read)
        - route drill-in shows a `SimpleMetricCard` grid for runs: only metrics with samples, whole section hidden without Watch data (iPhone-only runs usually still get cadence from phone steps); 4 running-dynamics types added to HK readTypes
        - final screen order (user decision — dynamics are least actionable): stats grid → map → speed/pace chart → elevation chart → running dynamics

### IOS-00126 Catalog v6 — first TestFlight harvest lands
    - source: first `unrecognized-exercises.txt` report from the TestFlight radar (app 0.5 (2), catalog v5) — 9 names, all resolved
    - 7 new cases: `bicepCurl` (no curl existed at all), `ballSlam`, `dips` (fixed-support variants; `ringDips` stays separate), `splitJerk` (consistent with the pushJerk/cleanAndJerk granularity), `medicineBallSquat`, `medicineBallBoxStepUps`, `kettlebellDeadlift` (user decision: equipment changes the load profile → own case, like `kettlebellClean`)
    - 2 alias extensions: "single arm swing" → `kettlebellSwing`, "dumbbell overhead extension" → `tricepsExtension` (naming variants, same movement)
    - decision: NO equipment-based `MovementCategory` — catalog categorizes by movement pattern (kettlebell precedent); med-ball cases go to `.mixed` like `wallBalls`, and join the `requiresWeight` override list (a ball is always load)
    - catalogVersion 5 → 6 in the same change; versioned re-match repairs history; golden tests extended with all 9 harvested names verbatim (85 cases green)
    - backlog idea (from discussion): show preserved raw name (`unmatchedName`/`customName`) as a subtitle next to the canonical name for aliased matches — requires unifying two conflicting invariants (analytics keeps it as provenance, plans clear it on re-match)

### IOS-00127 PR Board — dark redesign, all score types, Rx/Scaled split (closes milestone M-1)
    - branch: `dev/IOS-00127/IOS-00127` (continuation of the certification-project ticket)
    - full visual redesign of all 4 PR Board screens in the Summary-style dark identity (mockup "Tablica PR — redesign"): shared `PRBoardPalette` + `.prCard()`, hub hero (N/M counter, category share band, latest-PR row), category cards with SF-symbol tiles + progress bars, uppercase accent section headers, score pills / dashed "enter result" on the list, detail hero with type/RX/PR chips + fact chips (date, ×BW, RPE); detail layout driven by a `Layout` enum switch (empty / single / progressing), empty state centers without a ScrollView
    - `PREntry.context` became optional (nil = user never declared it, same convention as `isRx`): editor segment gains a "—" state, history chips render only when declared; migration v13 rebuilds `prEntryRecords` (SQLite can't drop NOT NULL in place) and rewrites historical default 'fresh' to NULL
    - `scalingNote` (what was scaled) folded into the same v13 before it ever shipped: editor asks "What did you scale?" only while Scaled is selected, note shows in history rows and in the hero's scaled row; switching back to Rx never smuggles a stale note
    - S-03 all-score-types-controls DONE: one `parsedScore` validator per movement type; time via `TimePickerField` in its own Result section (palette blended into the Form surface), AMRAP via `DNFFields` stepper tiles, reps via numeric row; `supportsEntryForm` guard removed — every catalog movement accepts entries; review follow-up F3: chart filters entries to the movement's score type (D4 consistency)
    - S-04 rx-scaled-split DONE: benchmark hero shows both PRs (Rx big + elevated Scaled row with note and date; scaled-only best stays the hero per D2), progress chart plots Rx and Scaled as separate series with a legend (mixed line would fake progress on standard switches)
    - chart year picker: accent chips over the chart appear from 2 years of data; default = newest year with entries, stale selection falls back automatically (mixing years squeezed points into unreadable clusters)
    - localization sweep: 57 PL entries added across both catalogs (editor, alerts, hub/list/detail, categories/subgroups/equipment/context; "%lld entries" with full plural forms); "Strength" key collision resolved with a dedicated "Strength category" key (plain key stays "Trening siłowy" for workout types)
    - caveat: v13 was edited in place (allowed — never committed/shipped; phone still on v12 gets the final shape), so txhe simulator DB was auto-erased once by the DEBUG `eraseDatabaseOnSchemaChange` predicate; MigratorTests cover the v12→v13 data path (fresh→NULL, values intact) — suites: SharedModels 61, AppDatabase 25 green
    - done: S-03/S-04 are `done` in `context/foundation/roadmap.md`; still pending: user field-checks all score-type forms and the dual-PR hero

### IOS-00128 PR suggestions from Summary — the catalog bridge goes live
    - branch: `dev/IOS-00128/IOS-00128`; also closes milestone M-1 in roadmap.md (S-03/S-04 flipped to done)
    - after a workout, the Results section compares each strength exercise's heaviest entered set against the PR Board (via the previously dormant `PRMovement.exerciseType` bridge) and shows a "New record?" card when the set beats the current best — or when the movement has no entries yet (board seeding); field-tested on device
    - tapping opens the PR entry editor prefilled: weight from the set, date = workout day (`HKWorkout.startDate`, fallback: session date), context = In WOD (the nil-context work pays off); user confirms Rx/equipment consciously — no silent auto-insert
    - `PRSuggestionBuilder` (new, pure): strength-only by design (benchmarks/timed cardio are tested separately and entered by hand — auto-detection sketch parked in roadmap); ambiguous reverse bridges (`.deadlift` → 2 movements) resolved by catalog order; a mismatched-type best (D4 fallback) yields no suggestion rather than comparing kg to seconds
    - `WorkoutResultsFeature` grew a one-shot `prEntries` snapshot (`PREntryClient.fetchAll`, new) instead of `@FetchAll` — the State must stay Equatable for the read-only ActivityDetails embed, which is double-guarded to never suggest or read; snapshot refreshes when the editor sheet closes, so a beaten suggestion disappears by itself
    - BUGFIX en route: `PREntryClient.save` built the record Draft field-by-field and silently dropped the day-old `scalingNote` column — scaling notes never persisted; the Draft now names it (trap: adding a record column requires touching this hand-written Draft init)
    - device log analysis: `PRResolver ... mismatched type` console spam traced to a legacy weight-on-pull-up entry from the pre-D4 window (S-02-era editor saved everything as weight); D4 partition correctly kept it out of rankings — user deletes the row in-app; migration v13 confirmed safe on real device data
    - backlog: dedupe of the D4 `reportIssue` telemetry (one bad row logs on every @FetchAll recompute) — deliberately NOT done now: a dedupe registry needs mutable state in a pure function and would break the `withKnownIssue` defensive tests that expect the issue on every call

### IOS-00129 Boxing rounds timer — plannable work/rest intervals in the live session
    - branch: (user assigns)
    - new `.intervals` WOD type + `IntervalPlan` (work/rest/rounds) as an optional field of the plan's JSON blob — zero SQL migration; plan editor gets three steppers for it; iPhone-only, Watch stays a bare HR source
    - `IntervalTimerFeature`: deadline-driven engine (scheduled wake-ups, no per-tick store actions), 3 s countdown, session pause freezes time, reversible ▶︎/◀︎ navigation (skip has an undo instead of confirm dialogs)
    - tile matches the session screen (`styledGroupBox` + HR-zone accents, GREEN "BOX" / RED rest), white 84 pt digits, inner state ring glowing in the final 10 s; hidden by default — the toolbar ⏱ becomes a Stopwatch/Intervals menu, exclusive both ways
    - signals via AVAudioSession `.playback` (plays through the silent switch and a locked screen): −10 s = single bell, round end + finish = bell burst from "Boxing Bell" by Benboncan (freesound, **CC-BY — TODO attribution in About**); round start = haptic only
    - follow-ups: remember the last ad-hoc config (`@Shared(.appStorage)`) — still open; scan convention for intervals — done later, the scan reads work/rest intervals; known gap: rest = 0 s ⇒ no round-end bell (accepted)

### IOS-00130 Rounds timer polish — mute, landscape clock, signal tuning
    - branch: (user assigns)
    - persisted signal mute (`@Shared(.appStorage)`, gated in the reducer): speaker button next to the state pill on the tile — needed because `.playback` bypasses the system silent switch
    - landscape "gym clock": new `IntervalTimerLandscapeView` (glass card, 130 pt digits) shown ONLY while rounds run; zones card gets a ⏱ switch, the clock a ♥ back-switch, side column swaps MAX/AVG for intensity % (zone color) + live HR
    - shared display helpers extracted to `IntervalTimerFeature+Display` (accents, labels, countdown math) — portrait and landscape can't drift; toggle rides the existing `isIntervalTimerVisible`
    - signal tuning: new bell on the LAST second of rest (announces the round), ALL haptics removed (the phone lies across the gym) — round start is now fully silent by design
    - follow-up: Stats tab auto-refresh loop diagnosed (HK observer → un-debounced `pullToRefresh` cascade in `StatsFeature`) — fix pending as a separate task

### IOS-00131 Rounds analysis in activity details — per-round HR + recovery
    - branch: (user assigns)
    - HealthKit-NATIVE persistence: the timer marks each finished work/rest segment as `HKWorkoutEvent(.segment)` with metadata (round index, kind) on the live builder — rounds live INSIDE the workout, zero own tables/migrations (rejected: SQLite outbox draft, `HKWorkoutActivity` — multisport machinery unfit for 30 s rounds)
    - capture path: `IntervalTimerFeature` delegate → `SessionFeature` → `SessionClient.addRoundSegment` → `WorkoutSession` protocol (default no-op) → `iPhoneWorkoutSession`; scope = iPhone-standalone (watchPrimary relay → IOS-00132)
    - `RoundsAnalysis` (SharedModels, pure): per-round min/avg/peak, recovery drop per rest (peak anchor spills 5 s into the rest for cardiac lag, clamped ≥ 0), avg work HR, hardest round, "recovery fades after round N"
    - ActivityDetails: entry card at the bottom (only when the workout carries our segments) → `RoundsDetail` screen: 4-stat grid + 3 charts in the minute-chart language (zone-gradient range capsules + avg dots, recovery bars colored by the ZONE recovered to, HR curve with green round bands)
    - side fixes while there: facade cleanup of `ActivityDetailsView` (named sections, extracted buttons), bottom safe-area gradient seam (`.ignoresSafeArea()` in 3 detail views), inverted localization key `"Dodaj plan"` → `"Add plan"`
    - pending: on-device verification with real HR (sample density per 30 s round, 5 s recovery anchor); follow-ups: mini capsule strip on the entry card, warm-up/cooldown steps (parity with Watch custom workouts)

### IOS-00132 Rounds capture on watchPrimary — HK mirroring relay
    - branch: (user assigns)
    - gap found on a real workout: user trains with the Watch as the HR source (= watchPrimary, the Watch owns the builder), so IOS-00131's iPhone-only capture silently dropped the rounds — no analysis card
    - relay over the HK mirroring channel (NOT WatchConnectivity — reliable regardless of reachability, per R2): `RoundSegment` is now `Codable`, new `WatchWorkoutEvent.roundSegmentCompleted`, `WorkoutModeRouter.addRoundSegment` branches per mode (`sendDataToWatch` on watchPrimary)
    - Watch (`WatchWorkoutSessionManager`): intercepts the case in `didReceiveDataFromRemoteWorkoutSession` BEFORE the feature stream and — as the builder owner — persists `HKWorkoutEvent(.segment)` itself; `AppFeatureAW` gets an explicit no-op case (unreachable, WC path); read/analysis side untouched
    - accepted gaps: no retry queue on a dropped mirroring link, a segment finishing right at workout end may lose the race to `finishWorkout()`, past workouts not recoverable (finished HKWorkout is immutable)
    - pending: on-device test of the full watchPrimary flow (both targets rebuilt — an old Watch build ignores the new event and behaves like pre-fix)

### IOS-00133 Watch workout recovery — auto-save after crash / battery death
    - branch: `dev/IOS-00133/IOS-00133`
    - gap found on a real workout: Watch battery died mid-watchPrimary session → `finishWorkout()` never ran → workout lost, even though HealthKit had all samples persisted outside the process; recovery existed but hid behind a launch alert ("End now" / destructive "Discard") the user may never see (fullScreenCover covers it, background relaunch renders no scene)
    - recovery now auto-finalizes without asking: single-flight `recoverStuckSession` (recover → normal `end()` flow → workout saved), alert + discard path removed — an unwanted save is deletable in Health, a discarded workout is gone forever
    - `handleActiveWorkoutRecovery()` in `WatchAppDelegate` — the system crash-relaunch hook recovers directly (via `@Dependency` client), covering background relaunches where `onAppear` never fires
    - launch race fixed: recovery completes BEFORE subscribing to `WorkoutConfigurationStream` (buffered, nothing lost), so a fresh start can no longer fight the recovered session over the manager's session/builder
    - accepted gaps: iPhone in-memory extras (effort points, plan link, class recap) not recoverable — future ticket; Apple does not document recovery after a full power-off boot → manual device test (drain battery mid-workout, recharge, launch, check Health)
    - review round (3 subagents; existing flows traced clean): bounded `stopActivityAndWait` (10 s timeout + continuation resumed on `.ended` and `didFailWithError` — a zombie session may never report `.stopped`, and the sequenced launch effect would have blocked all future starts), `start()` gated behind the same single-flight recovery (closes the WC `.workoutStarted` fallback race on all 3 entry points), transient HK failures no longer cached as "nothing to recover" (retryable results clear the cache), recovery snapshot delivered once (no duplicate log transfer per re-appear); leftover: 4 orphaned alert keys in Watch `Localizable.xcstrings` to delete via Xcode UI
    - low-battery warning at ≤5% (D): new `WatchDeviceClient` (polled `batteryLevel` — watchOS has no low-battery callback — plus warning haptic), once-a-minute poll during the session, one-shot full-screen overlay "End workout / OK" — ending now is the only guaranteed save, since post-power-off recovery is undocumented; no banner, no auto-end by design; system presentations over the paged TabView proved broken on watchOS 26 (alert → UIKit assertion trap, sheet → rendered but dead to touch on device), so the warning joined the proven saving/summary overlay chain (the 4 new keys are translated into all five languages)
    - review round 2 (post-commit): `sessionStoppedContinuation` double-resume race fixed with a dedicated lock (timeout task vs delegate callbacks — CheckedContinuation traps on double resume); 5% threshold compared as rounded integer percent (`Double(Float(0.05)) > 0.05` silently made the guard behave as ≤4% — found on a real device test); late battery poll can no longer sheet over the "Saving…"/summary screen
    

### IOS-00134 Prominent workout tab — iOS 27 TabRole migration
    - the workout tab was declared `role: .search` purely to borrow the tab bar's separated "prominent" pill; the search role carries semantics the tab never implemented (magnifier symbol, the `.searchable` contract, VoiceOver "Search", the field transform on selection)
    - iOS 27 adds `TabRole.prominent` — the official API for exactly that treatment; role selection moved out of the `Tab(…)` call into `tabRole(for:)`, so the tab content builder keeps one stable shape instead of branching into `_ConditionalContent`

### IPAD-00099 GymRoom narrowed to iOS
    - dropped the unused macOS and visionOS platforms left by the multiplatform template, which let the scene manifest and launch screen keys lose their per-SDK conditions

### IOS-00135 Implement dimension — movement and equipment split apart

    - the catalog grew combinatorially: every implement variant of a movement needed its own alias, so `goblet squat` carried four of them and still missed `kettlebell goblet squats` over a single plural "s"
    - `ExerciseType` now describes the movement alone; `Equipment` rides alongside it on the plan exercise and on the log, with `defaultEquipment` per movement so a name only spells out the implement when it is unusual ("DB Snatch", never "BB Snatch")
    - the matcher normalises the name, tries the catalog whole, and only then strips an implement token — that order keeps every existing match intact while filling the unknown bucket
    - 48 implement-baked aliases removed, 3 base aliases added, 4 kept where stripping would misfire (`barbell row` minus the barbell is the rower)
    - catalog v7 adds `snatchBalance`, `goodMorning` and a regrouped burpee family — `burpeePullUps`, `burpeeOverDumbbell`, `burpeeBoxJumpOvers`, `burpeeBroadJump`, `burpeeToTarget` — clearing the app 0.7 unrecognized-name harvest
    - `burpeeBoxJumpOvers` splits off `burpeeBoxJumps`: clearing the box is a different standard from landing on it, so past "burpee box jump over" rows move to the new movement
    - the weight field now follows the implement rather than the movement category, and analytics track each implement variant as its own row
    - migration v14 adds a nullable `equipment` column; the re-match job backfills it, but only for rows still in the unknown bucket — elsewhere the raw name no longer exists

### IOS-00136 Exercise log write path — duplicate saves, dropped equipment, dead metrics
    - pulled the live database off the phone: 129 exercise rows where the saved results hold 104, inflating tonnage by 37% (75.1 t reported against 47.1 t performed) and every movement counter with it — front squat read 6 sessions against 3
    - the save minted a fresh row id each time, so the upsert keyed on the primary key never matched and re-editing a result appended a whole second copy of the WOD; the sibling `WorkoutPlanScore` had carried that exact guard, with a comment, since July
    - the row id now comes from the result's own exercise id, which round-trips through the saved score — the primary key becomes the natural key, and a movement legitimately repeated inside one WOD still keeps its separate rows
    - `equipment` was lost twice on the way to disk: the log never received it from the summary, and the client hand-listed 25 fields into a draft that omitted it — building the draft from the record closes both, and stops the next column from vanishing the same way
    - migration v15 drops the earlier copies, keeping the newest save batch per score because it carries the corrections the earlier ones lack; batches sit seconds apart against milliseconds within one, so genuine repeats survive
    - volume load has been computed since April but landed once in 129 rows: it reads the raw fields instead of the effective ones resolved two lines below, and its parser turns "15x" into zero reps
    - the PR board and the training log describe the same barbells without ever meeting — three of seven personal records have a twin row on the same date at the same weight, all flagged `isPR = 0`, while the log holds two single reps at 100 kg clean that the board still records as 80

### IOS-00138 Training readiness on the Watch — a second state beside the workout

    - branch: `dev/IOS-00138/IOS-00138`
    - outside a workout the Watch showed nothing but a black "Waiting for workout…" screen, while training readiness lived only in an iPhone widget — deciding whether to push or back off meant reaching for the phone
    - the idle screen becomes two pages: the readiness score with its level and how fresh the reading is, and the existing waiting screen; tapping the score drills into resting heart rate, HRV, sleep and previous-day load, each against its 7-day baseline
    - readiness stays calculated on iPhone and the Watch never queries HealthKit for it — `HealthHub` is iOS-only structurally, not by an oversight in its manifest, and its dependency graph does not close on any other platform
    - the result travels over the WatchConnectivity application context, a single overwritable slot that does not queue, so a day of debounced recalculations costs one delivery instead of one per recalculation
    - the payload carries per-component scores and baselines — unlike the widget's, which drops them — and rebuilds the domain result on arrival, so the Watch reuses the existing level colours, component statuses and localized metric names rather than growing a third copy of the thresholds
    - a workout still covers the whole screen and its flow is untouched: the tabs live under the cover, so the start/save race handling and crash recovery are unchanged

### IOS-00139 Exercise equipment selection — show and correct scan mapping
    - branch: `dev/IOS-00139/IOS-00139`
    - show the equipment resolved from a scanned exercise and allow correction in the exercise editor before the plan is saved
    - distinguish automatic resolution, explicit equipment, and explicit no-equipment; an explicit choice must survive catalog rematching and workout logging
    - current implementation in progress: equipment selector in Exercise Editor, equipment display in plan details and active workout summary, hidden for cardio/mobility, explicit selection passed into result input and persisted on exercise logs (schema v16)
    - SharedModels, AppDatabase, and the WorkoutMirrorLive iOS Simulator scheme compile; xcstrings JSON validates
    - pending: field-check scan → edit → save → result → history flow

### IOS-00140 Show planned exercises in the activity list
    - branch: `dev/IOS-00140/IOS-00140`
    - when a completed activity is linked to a plan, list only exercise names in the activity card; use saved result names when available and fall back to the linked plan snapshot before results are entered
    - keep HealthKit-only activities unchanged; hide the exercise section when the linked plan has no exercises
    - appearance matches plan cards: centered `.caption` text, secondary color, names separated by ` · `, up to two lines; no heading, bullets, reps, or weights
    - names are read once per list load through the plan-score client (only visible workouts) and refreshed after closing details; the view only renders the text
    - verified locally, merged to `develop`

#### Follow-up ideas — activity history (backlog, no task IDs)
    - tap an exercise name to open its history and progress chart, with sessions ordered by date
    - compare the current workout with the previous occurrence of the same exercise; later add best result/PR where the movement supports a meaningful comparison
    - add an exercise frequency view (sessions per week/month) alongside the existing performance trends

### IOS-00141 Activity list filters — exercise search and filter menu
    - branch: `dev/IOS-00141/IOS-00141`
    - navigation bar: a magnifier that opens an exercise search field (closing it clears the search) and one filter menu with submenus for sort, period, and activity type; replaces the old combined sort/date menu
    - activity type submenu: single choice, "All", only types present in the loaded period, icon and workout count per type; the filter icon fills while a type is picked
    - search and type filter combine; an empty result shows the system search-unavailable view; the filter menu stays available on an empty list so the period can be widened
    - the magnifier search is a reusable navigation bar component, matching the search pattern from Smaczny Posiłek
    - limits: filters are not remembered between launches; exercise search covers plan-linked workouts only, within the loaded period
    - pending: build, on-device check (title hidden while searching, toolbar order); Polish translations for new strings — done later

### IOS-00143 Team — Firebase foundation (develop)
    - branch: `dev/IOS-00143/IOS-00143`; first step of the Team tab (private groups, QR invites, daily plan, day/week leaderboard); plan in `PLANS/IOS-00143-team-v01.md`
    - develop only: separate Firebase project `myfitnessjournal-dev` (Firestore `eur3`, anonymous auth); release (`myfitnessjournal-e8d43`) comes later
    - A: config file chosen by bundle ID (`GoogleService-Info-Dev.plist` for develop, `GoogleService-Info.plist` for release), so both can live on every branch; Crashlytics dSYM upload follows the same rule; FirebaseAuth and FirebaseFirestore linked
    - B: Firestore rules and indexes versioned in the repo (groups, members, invites, daily plans, entries)
    - C: Team domain types in SharedModels, no Firebase: invites, entries, score normalization, day ranking, week standings, measurement window
    - D: `TeamClient` with a Firestore-backed service; the rest of the app never imports Firebase

### IOS-00144 Team tab — groups list, create group, group screen
    - branch: `dev/IOS-00144/IOS-00144` (from `dev/IOS-00143/IOS-00143`); plan in `PLANS/IOS-00143-team-v01.md` (T1)
    - A: Team tab in the bottom bar (replaces the unused Sharing placeholder) with a Private/Public switch; Private lists the user's groups live, Public shows a "coming soon" view; first visit signs in anonymously
    - B: "New group" sheet — name of 3–40 characters, shows the name other members will see (nickname → first name → Athlete-XXX)
    - C: group screen with members and "Leave group" behind a confirmation

### IOS-00145 Team — QR invites with statuses
    - branch: `dev/IOS-00145/IOS-00145` (from IOS-00144); plan in `PLANS/IOS-00143-team-v01.md` (T2)
    - A: invite sheet on the group screen — QR valid for 7 days and reused until it expires; live list of who scanned it with status; revoke replaces the code
    - B: scanner in the Team tab — non-invite codes are rejected; the card shows group, inviter and validity with Join / Later / Decline
    - C: "Invitations" section in the Team tab with pending, still-valid invites and Join / Decline
    - limit: someone who joined, left and scans the same code again keeps the old "joined" status — they need a new code

### IOS-00146 Plan import keeps interval timer and equipment
    - branch: `dev/IOS-00146/IOS-00146` (from IOS-00145)
    - the identity-renewing copy used by QR import (and, next, by Team plan download) dropped the round timer of interval workouts and each exercise's equipment and equipment selection
    - the copy now carries all three; nothing else changes

### IOS-00147 Planned minutes per block and a 60-minute class budget
    - branch: `dev/IOS-00147/IOS-00147` (from IOS-00146)
    - A: every workout block carries its minutes in the class, separate from the WOD time cap; old plans fall back to the cap; plan lists and detail show the real class length (a strength block no longer counts as 0)
    - B: plan scanning asks the model for every section's minutes, adding up to at least 60
    - C: "Time in Class" in the block editor and a "Class Length" bar (N of 60 min, missing / +X) in the plan editor

### IOS-00148 Team — today's plan: publish, preview, download
    - branch: `dev/IOS-00148/IOS-00148` (from IOS-00147); plan in `PLANS/IOS-00143-team-v01.md` (T3)
    - A: a plan copy downloaded from a group remembers its group plan (`teamPlanId`, migration v17); editing the copy drops the link
    - B: "+" on the group screen publishes today's plan from Plans with a scored block; at least 60 minutes ("Fill to 60 Minutes" helps); one plan per day, only its author may replace it
    - C: "Today's Plan" card on the group screen with Preview (same plan view as Plans) and Download to Plans; a second download is prevented ("In Your Plans")

### IOS-00149 Team — send the result from the Summary
    - branch: `dev/IOS-00149/IOS-00149` (from IOS-00148); plan in `PLANS/IOS-00143-team-v01.md` (T4)
    - A: the entry is built from the scored block (a capped For Time stays below finishers), effort and covered minutes inside the plan window, warm-start and late flags; writes are queued and never block saving
    - B: "Send to <group>" card on the Summary of a downloaded group plan — on by default, Rx/Scaled, kcal only with consent; works for iPhone workouts and for "complete results" after a Watch workout; editing results updates the same entry
    - v0.1 limits: kcal is the whole workout's active energy (not only the window); the warm-start flag uses heart rate only (no check of a workout just before)

### IOS-00150 Team — today and week leaderboard
    - branch: `dev/IOS-00150/IOS-00150` (from IOS-00149); plan in `PLANS/IOS-00143-team-v01.md` (T5)
    - "Leaderboard" section on the group screen: Today / Week, Score / Effort, Rx / Scaled
    - Today: live ranking of the scored block (finishers before capped, unranked at the bottom); Effort ranks only entries with the current weights version
    - Week: sum of daily places Monday–Sunday, a missed day = last place + 1, ties go to more workouts
    - badges: kcal (when shared), ✓ HR, measured X/Y min when coverage is under 90%, started warm, edited, late

### IOS-00152 Team — points first, day navigation, plan published as is
    - branch: `dev/IOS-00152/IOS-00152` (from IOS-00151)
    - the plan is published unchanged and the author's own plan becomes the group copy (no duplicate in Plans); the owner sets a points window (60–120 min) instead of filling the plan to 60 minutes
    - the leaderboard ranks by effort points by default, everyone together; the score lens keeps Rx / Scaled; the week sums points and kcal with the workout count
    - day navigator on the group screen (arrows and a Monday–Sunday strip with plan dots); plan and ranking follow the chosen day; past days are view-only
    - empty cards use the system empty state with a fixed height and an "Add Plan" link for today; "+" in Team opens Create Group / Scan Invite; the group's QR moved into its "…" menu
    - B: results per block — the author turns each block's result on or off when publishing (blocks without a comparable result are greyed out, zero is allowed); the Summary sends every entered block result; one rule decides each block type's result kind
    - B: leaderboard filters (ranking: points or a block, Rx / Scaled for blocks only, day / week) as glass menus in the section title; the card holds only the list
    - B: day navigator reworked — week strip card first, then glass arrows around the day and date

#### Follow-up — Team group identity (backlog, no task ID; after IOS-00152)
    - the owner picks the group's colour from a fixed palette and a short name (badge initials) when creating the group, and can change both later
    - both are stored in the group document (palette index, not a raw colour); groups without them keep today's look (tab colour, first two letters)
    - Firestore rules accept and validate the new fields — deploy the rules before shipping the app, the create rule whitelists fields
    - the group list badge and the group screen use the group's colour

### IOS-00153 Plan scan — parsing backends behind one seam
    - branch: `dev/IOS-00153/IOS-00153` (from develop); plan in `PLANS/IOS-00153-scan-backends.md`
    - `WorkoutScanInput` (photo + OCR text) replaces the bare string at the strategy seam; a default extension keeps text-only backends untouched
    - `WorkoutParsingBackend` enum persisted as an app setting; `WorkoutParsingStrategyFactory` turns it into a strategy
    - `WorkoutExtractionClient.parseWorkout` takes the input and the backend; `ScanPlanFeature` hands over the photo it already holds
    - DEBUG picker on the scan screen switches the backend at runtime; behaviour unchanged (claudeText is the only case until IOS-00155)

### IOS-00154 Plan scan — Claude API contract on the current DTO
    - branch: `dev/IOS-00154/IOS-00154` (from IOS-00153); plan in `PLANS/IOS-00154-claude-api-contract.md`
    - structured outputs (`output_config.format`) with enums for section type and rounds; the mapper stops guessing from free text
    - prompt caching, Sonnet 5.5, thinking `between_tools` + effort low; response decoded as content blocks with `stop_reason`
    - prompt stops inventing warm-up / cool-down and padding to 60 min (editor already does both); section notes wait for a field in IOS-00157
    - harness run on f1–f7 before and after; expectations added for f7

### IOS-00155 Plan scan — ClaudeVisionStrategy becomes the default
    - branch: `dev/IOS-00155/IOS-00155` (from IOS-00154); plan in `PLANS/IOS-00155-claude-vision.md`
    - photo sent as an image block, downscaled to the token budget; OCR text passed only as an untrusted hint
    - mandatory crop before upload (names on whiteboards) and a one-time disclosure that the photo leaves the device
    - on-device comparison text vs photo vs photo+hint on the handwritten board: photo alone wins (two WODs, Rx tiers, fewer tokens); the hint is kept only as a comparison backend
    - default backend switches to claudeVision (photo only); claudeText and claudeVisionWithOCRHint remain selectable
    - B: the photo path skips OCR and the text step (photo → "Analyzing photo…" → preview); OCR and the editor stay for claudeText; gallery crop done in IOS-00162; the upload disclosure was dropped in IOS-00162, and IOS-00198 later added the AI consent

### IOS-00156 Plan scan — Apple Foundation Models backends
    - `FoundationModelsStrategy` restored from git (removed in IOS-00106) and rewritten for image input (`Attachment`, iOS 27) with a `@Generable` DTO mapped to `ExtractedWorkout`
    - `FallbackParsingStrategy` decorator: Apple backend unavailable or empty result → claudeVision
    - `PrivateCloudComputeStrategy` as the same session on a different `LanguageModel`, behind the entitlement
    - decision recorded: min iOS 27 vs a single `#available` inside the factory
    - harness run with the Apple backends on the same fixtures

### IOS-00157 Plan scan — schema v2 and plan fields
    - branch: `dev/IOS-00157/IOS-00157` (from IOS-00155); plan in `PLANS/IOS-00157-schema-v2.md`; A = plan fields + threading, B = ScannedBoard v2 + prompt + mapper
    - A: `SetUnit`, `MovementSegment`, `LoadTier`; `notes` / `everySeconds` on the workout, `perSide` / `isMaxEffort` / `segment` / `loadTiers` on the exercise, `unit` / `percentOfMax` / `isMaxEffort` on the set; threaded through drafts, withNewIdentity, catalog rematch and the editor; old plans decode unchanged, share codec stays at 1
    - B1: `ScannedBoard` v2 DTO (closed enums, sentinels instead of optionals) + `toTrainingSession` (format → block type table, ladder → sets per round movement, loads → tiers + rounded kg pair, EMOM → `everySeconds`, `IntervalPlan` only for intervals)
    - B2: prompt v7 (~1.3k words) under `ClaudeBoardOutputSchema`; `ClaudeBoardMapper`; strategies, client and scan feature return `ScannedBoard`; `check_v2.py` harness: 315 ok, 3 left on the garbled OCR rescan (photo path on device)
    - `ExtractedWorkout`, `ClaudeWorkoutMapper`, `ClaudeWorkoutOutputSchema` stay in the tree unused until a cleanup commit

### IOS-00158 Plan scan — validators and the review card
    - branch: `dev/IOS-00158/IOS-00158` (from IOS-00159); plan in `PLANS/IOS-00158-review.md`
    - `ScanReviewValidator` in SharedModels: hard stops (no plan, empty block), board doubts (model `uncertain`, default cap applied, ladder/rounds fix, duplicate names) and plan rules (EMOM cap vs cadence, For Time without cap, load > 300 kg, women heavier than men, movement outside the catalog)
    - the preview opens right away with a "To check" card and badges on the flagged blocks and movements; Save stays disabled until every finding is closed
    - rules re-run after each edit and close on their own; doubts close by "OK" or by editing their block
    - no re-ask of the model, no value pickers — the plan editor is the fix path

### IOS-00159 Plan scan — stats and Summary consumers
    - branch: `dev/IOS-00159/IOS-00159` (from IOS-00155-B); plan in `PLANS/IOS-00159-consumers.md`
    - plan detail shows the schema v2 fields: EMOM cadence chip, block notes, per-side target, buy-in / cash-out badge, max effort, load tiers instead of the M/W pair, set unit / percent / max in planned sets
    - Summary strength card renders every movement of a superset (section per lift, heaviest set names its lift, PR per lift); plan rows visible before entry
    - volume load repeats the per-round target by the block's rounds and doubles per-side movements (`ExerciseLogInput.volumeMultiplier`, applied at save time; old logs unchanged)
    - EMOM scores like Tabata: per-exercise reps summed into `forReps`, field left blank for entry, team board ranks it as published
    - `tempoPerRound` divides by the block's rounds instead of the exercise count

### IOS-00160 Exercise catalog — names from scanned boards
    - branch: `dev/IOS-00160/IOS-00160` (from IOS-00158)
    - new cases: side bend, face pull, any machine (cardio of choice); bicep curl learns the alternating / "alt." spellings
    - `catalogVersion` 8 so the re-match job repairs plans saved with these names as unknown
    - golden names added to `ExerciseTypeMatchingTests`

### IOS-00161 Plan scan — remove the schema v1 DTO
    - branch: `dev/IOS-00161/IOS-00161` (from IOS-00160)
    - `ExtractedWorkout` + mapper (SharedModels) and `ClaudeWorkoutMapper` + `ClaudeWorkoutOutputSchema` (HealthHub) deleted; nothing called them since IOS-00157-B2
    - flow docs in `ClaudeAPI/` rewritten for schema v2; v1 harness moved to `PLANS/scan-eval/legacy-v1/`

### IOS-00162 Plan scan — crop, upload disclosure, state rename
    - branch: `dev/IOS-00162/IOS-00162` (from IOS-00161)
    - a photo from the library goes through `PhotoCropFeature` (corner handles, "Use the whole photo") before the scan; the document camera keeps its own crop
    - `ScanPlanViewState.processingOCR` → `.analyzing`
    - no upload alert: the photo-library permission is the one consent step the user is asked for

### IOS-00163 Plan editor — remove per-block class minutes
    - branch: `dev/IOS-00163/IOS-00163` (from develop)
    - the Team points window (IOS-00152) replaced the 60-minute class budget, so "Time in Class" per block, the "Class Length" bar and the fill-to-60 helper had no consumer left
    - `WorkoutSessionNew.plannedMinutes` removed from the model, draft, re-match and import copies; class length is now warm-up + time caps + cool-down (display only)
    - the scan mapper no longer estimates block minutes ("cap + 3"); written minutes still feed warm-up / cool-down

### IOS-00164 Plan start — device picker
    - branch: `rel/IOS-00164/IOS-00164` (from release 0.9.1)
    - "Start Workout" in plan detail opens a sheet with the same `DeviceView` as a free workout; the session starts with the chosen `DeviceOption`
    - before, a plan start passed `requestedDevice = nil` (auto-detect), so a paired Watch always won, even one left on the charger
    - `nil` stays only as a defensive fallback in `SessionFeature`

### IOS-00165 Team — start the workout from the group
    - branch: `rel/IOS-00164/IOS-00164` (on top of IOS-00164)
    - today's card downloads only: an arrow icon in the header that becomes the "In your Plans" badge
    - the plan preview gets "Start Workout" in the bottom bar (activity icon, as in plan detail); it opens the device picker and the session runs from the group screen on the copy in Plans (fetched by `teamPlanId`)
    - past days remain view-only

### IOS-00166 Team — owner deletes today's plan
    - branch: `rel/IOS-00164/IOS-00164` (on top of IOS-00165)
    - "Delete Today's Plan" in the group menu, owner only, today only; a plan with no results goes at once, one with results asks first
    - `TeamClient.deletePlan` removes the plan document and its `entries` subcollection in one batch (rules already allowed the owner)
    - the card and the leaderboard clear through their listeners; members' downloaded copies stay in their Plans

### IOS-00167 Team — group list cards and counters
    - branch: `rel/IOS-00167/IOS-00167` (from IOS-00164)
    - group card built like the plan card: icon, name, "Your group · N members", then Plan today / Results / Your result columns; a day without a plan shows one line
    - invitation is one row: group, who invites, glass decline (confirmed by alert) and prominent join
    - group document carries `memberCount` and `lastPlan` (day, title, minutes, author, entryCount), moved in the same batches as membership, publish, first result and delete; rules let members touch only those two keys
    - "Your result" is one `myEntry` read per group with today's plan; a failed read leaves the column empty

### IOS-00168 Team — manage the group
    - branch: `rel/IOS-00168/IOS-00168` (from IOS-00167)
    - owner-only "Manage Group" screen: Edit/Save in the toolbar for the name, member cards in a plain List with swipe to transfer ownership or remove (activity-list pattern), delete in the editor-style bottom bar; every change confirmed by an alert
    - removing a member also closes the group's open invite codes and drops the member's scans, so the same QR cannot bring them back
    - deleting a group removes members, invites, plans and results in batches of 499, the group document last
    - group list: long press on a card offers Delete Group (owner) or Leave Group (member), both confirmed
    - rules: the owner may hand `ownerUid` to an existing member; invites and recipients become deletable by the owner
    - a leaving owner hands the group to the longest-standing member in the same batch; the last member leaving deletes it (closes the ownerless-group hole)
    - group list as card rows in a plain List: newest first, drag to reorder (order stored on the device as `teamGroupOrder`), swipe to leave or delete

### IOS-00169 Plan scan — generated warm-up / cool-down and the user's language
    - branch: `rel/IOS-00169/IOS-00169` (from IOS-00168)
    - scan preview offers "Generate" when the board has no warm-up or cool-down; only the missing sections are generated (10 min each, same client as the editor), failure shows an alert
    - generated notes answer in the device language but keep exercise names in English; the scan prompt asks for free-text fields in the device language via the per-request user prompt, so the cached system prompt stays unchanged
    - mapper no longer writes "Check: …" into block notes (the review card already lists those doubts); the rest line is localized

### IOS-00170 Team — hardening before 0.9.1 (2)
    - branch: `rel/IOS-00170/IOS-00170` (from IOS-00169); plan in `PLANS/IOS-00170-team-hardening.md`
    - A1 result dots never build a negative range; a drifted counter reads as unknown in the mapper
    - A2 deleting today's plan skips the alert only when the board is loaded and empty
    - A3 "Leave Group" waits for the member list, so the alert names the real successor
    - A4 rules validate `memberCount` and `lastPlan` shape on every update (deploy prod + dev)
    - B1 deleting the group dismisses once (parent only); B2 the session waits for the preview sheet's onDismiss; B3 notes generation is cancellable and blocks Save/Edit while running; B4 the saved group order is never pruned
    - C4 a failed day or week no longer blanks the other range; a lost connection says so and the board offers Try Again
    - C1 counters repair themselves: any member writes back memberCount and today's lastPlan once the screen has the data
    - C2 a republished plan shows "Plan changed" with the download arrow; downloading again replaces the copy instead of adding a second
    - D1 an invalid group name keeps the field open with a red rule instead of silently reverting
    - D2 DeviceFeature split into +State / +Action; D3 the seven dead IOS-00163 string keys removed

### IOS-00171 Workout start — one screen everywhere
    - branch: `rel/IOS-00170/IOS-00170`
    - starting from a plan or from a group now presents `ConfigurationFeature` with the activity taken from the plan, instead of a bespoke sheet holding only `DeviceView`
    - both paths gain what the main flow always had: close button, Bluetooth and Watch status, the device scanner
    - with a locked activity the device pick starts the workout directly, so the plan start keeps its single tap
    - `devicePicker` destinations and the three copies of the sheet are gone

### IOS-00172 Plan scan — every scan saved for diagnosis
    - branch: `dev/IOS-00172/IOS-00172` (from develop)
    - each scan writes `Documents/Diagnostics/ScanRuns/<timestamp>/` with the downscaled photo, the OCR transcript when the backend uses one, the board the model returned and a metadata file
    - `meta.json` records the backend, so a bad result can be attributed to the prompt or to Vision OCR rather than guessed at
    - a failed parse is recorded too: the thrown error lands in the metadata instead of vanishing with the screen
    - the whole recorder sits behind `#if DEBUG` and never throws — a failed dump must not take down the user's scan
    - no UI and no migration: `UIFileSharingEnabled` already exposes `Documents`, so the folders are reachable from the Files app without a cable
    - the dumps double as fixture material for `PLANS/scan-eval/`

### IOS-00173 Plan scan — what the board says survives the parse
    - branch: `dev/IOS-00172/IOS-00172` (shared with IOS-00172)
    - the four dumps of 07/11 showed three losses: an "alternating" snatch fell out of the catalog, the women's half of "12/9 cal row" lived only in prose, and "75% of body weight" was stored as 75% of a one-rep max
    - `targetValueWomen` and `LoadTier.Unit.percentOfBodyWeight` give those two numbers a field of their own, so a woman's target and a body-weight load stop being guesses
    - the prompt gains a FORMAT section: every format now states what it must fill, which ends the invented time caps and the dropped EMOM round count
    - an EMOM keeps its round count through the mapper, so six passes of twelve burpees log as seventy-two
    - a WOD's rep ladder moves to the block where it belongs: one chip in the header instead of ten "Set N" rows under each movement
    - `deathBy` joins the formats — the only shape the schema could not express, since it ends in failure rather than a count

### IOS-00174 WOD result — the ladder enters its own reps
    - branch: `dev/IOS-00172/IOS-00172` (shared with IOS-00172 and IOS-00173)
    - a capped For Time with a rep ladder asked for the same number twice: the score picker, then the reps of every movement — and the second entry kept the plan's total, logging 55 reps for a 31-rep effort
    - the reps now follow from the score; only the weight is still typed. `LadderScore` holds the arithmetic, counting a part-finished round across the movements in board order the way a scoreboard does
    - the write is scoped twice over: only a reps target, because after the save the unit suffix is the only thing marking calories as calories, and only a movement that follows the block's ladder rather than a scheme of its own
    - flipping to "not finished" no longer writes: the status segment is live on an untouched card, so syncing there would have stamped every movement with the steppers' zeroes
    - the second stepper names its ceiling ("4 of 21"), since in a ladder a round's number and its size are both plausible readings of the same box
    - switching a block's type in the editor clears the ladder, which no other type can express and no screen can clear by hand

### IOS-00175 Activity details — the results card is the call to action
    - a plan with no results yet carried its colour on an inner button sitting inside a neutral card, so the tap target read as a control rather than as the card it actually is
    - `styledGroupBox(tint:)` colours the whole card instead; the default stays neutral, so no other card in the app changes
    - the inner button drops its own background — two tinted layers of the same colour drew a visible frame inside a frame

### IOS-00176 Watch dies mid-workout — stop the iPhone claiming it is still running
    - branch: `dev/IOS-00176/IOS-00176` (from develop)
    - when the Watch app dies it reports nothing, so the iPhone keeps a Live Activity that says a workout is in progress; the id of that activity lived only in the process that started it, so after a relaunch nothing could end it and it stayed up to the system's own 8/12-hour cap
    - the app now reconciles at launch, as Apple's guidance says to: with no session to recover, every activity left behind is ended by enumerating them rather than by id — both the workout and the timer banner, since a session shows either one and reaping one strands the other
    - the sweep only reaps activities older than the launch that runs it: it is detached and can land after the user has already begun a new workout
    - a thrown recovery query deliberately does NOT sweep — a failure says nothing about whether a workout is running, and a banner ended wrongly is gone while one left standing only goes stale
    - each activity carries a `staleDate` of fifteen minutes: long enough to outlast HealthKit's batching and a pause, which stops the builder collecting and so looks exactly like silence
    - stale data gets its own neutral treatment rather than reusing the Watch-disconnect one — that indicator names a device an iPhone-only workout never had, and an orange alarm is the wrong thing to show for a rest between blocks
    - a mirrored session still cannot be ended from the iPhone: ending it relays to the Watch's primary session and would cut it off before it saves. The escape hatch closes the iPhone side only, and the comment that claimed otherwise now says so
    - detecting a silent death while the app runs is deliberately left out — it needs a durable watchdog with a multi-minute threshold, and these three changes already remove the visible symptom

### IOS-00177 Volume tells the truth — what is stored is what was done
    - branch: `dev/IOS-00177/IOS-00177` (from develop)
    - the per-exercise field meant one thing for For Time and AMRAP (per round), another for EMOM and Tabata (the block's total) and another for Strength (per set), while one formula `rounds ?? 1` was applied to all of them — so reps and volume disagreed about which one was the truth
    - the invariant now holds everywhere: an exercise stores the athlete's actual total for the whole block, and the plan's round count is spent at prefill instead of surviving as a runtime factor. `volumeMultiplier` is gone, and `volumeLoad` no longer takes one
    - `RoundScore` carries the arithmetic a flat block needs: rounds times a movement's own share, plus whatever of the partial round reached it. `LadderScore` stays separate — a ladder's round shrinks while every movement shares its size, here it is the other way round, and one signature covers both only by taking a closure
    - the score tiles now write the reps for an AMRAP and for a capped For Time without a ladder, the way the ladder already did; the unit travels with the number, since after the save the suffix is all that marks calories as calories
    - a multiplier was never persisted on the log row, so a weightless movement lost it entirely — `volumeLoad` returns nil without a weight. That is why a five-round block of pull-ups charted as one round, in every format, from the beginning
    - Mobility keeps the round count the mapper used to discard, and spends it the way Strength does: rounds become set rows
    - the plan editor stops offering a round count for an AMRAP — a format whose rounds are the result cannot carry a prescribed one that anything reads
    - rows written before this cannot be repaired from the log alone; the multiplier that would disambiguate them survives only inside the parent score's JSON. Backfill is its own ticket

### IOS-00180 Readiness follow-up — act on the review of IOS-00179
    - branch: `dev/IOS-00180/IOS-00180` (from develop)
    - heart rate coverage was the span between first and last sample, so a Watch worn until 21:00 and again from 08:00 read as eleven hours of continuous wear — sleep scored zero and the day lost fifteen points over a night with no data at all
    - the observer debounce stamped its timestamp after the await; the method is reentrant, so the morning's four observers walked past a window nobody had claimed, and an open night left every overnight sample triggering a full recalculation
    - the history rebuild treated "four missing components" as a refused permission, which is also what a day before the user owned a Watch looks like — one such day discarded everything already scored and repeated sixty days of reads on every launch
    - the background task expired without reporting completion, and a cancelled rebuild cleared a slot a newer one already owned

### IOS-00179 Training readiness — a score for the day, and a day that survives
    - branch: `dev/IOS-00179/IOS-00179` (from develop)
    - every window ended at a fixed clock hour that still lay in the future, so HealthKit answered with a partial reading: the same night scored 55 at 06:00 and 75 at 12:00. Windows are now anchored to the sleep session that actually closed — nothing ends in the future, and recalculating at noon or at midnight returns the same number
    - three of the four baselines averaged the day under test into the seven days it was compared against, damping every deviation towards zero; baselines now start one day back, as the activity one always did
    - the overall score normalises against the components actually present instead of adding to a fixed 50, so a morning without HRV is no longer scored lower than the same morning with it. The scale is recentred: 50 means every component sits on its own baseline and reads as Fair, not Poor
    - nothing was ever stored — `getTrainingReadinessHistory` returned an empty array while a finished trend screen waited behind it. Each scored day is now persisted (migration v18, keyed by the readiness day, upsert) together with the algorithm version that produced it
    - before the night closes the card says so instead of showing a retry overlay; the waiting state stays out of the shared `ContentState`, which fifteen other features depend on
    - one calculation issued about thirty sequential HealthKit queries; the four components now run concurrently and each baseline is a single query grouped in memory
    - second pass, after Apple shipped its own Readiness in watchOS 27: resting heart rate and activity load are per-day aggregates the system stamps with the start of the day they describe, so a window anchored to waking excluded yesterday's sample while today's did not exist yet — resting heart rate was silently absent from every morning. Both now read whole calendar days
    - baselines draw 7 days with data from a 49-day pool instead of the last 7 days, so a gap reaches further back rather than shrinking the sample; sleep baselines clip intervals to the window instead of dropping any that began before it
    - the night is the longest closed sleep session of the day, not the most recent: an afternoon nap is its own session, so an evening recalculation scored the day against the nap and overwrote the morning's row
    - history is rebuilt from HealthKit on first launch (60 days) — a readiness day is derived entirely from events that already happened, so a past day scores the same today as it did that morning. The day key became a calendar date, since a stored instant splits one local day into two rows after a time zone change
    - the two questions "is there anything to show" and "can this be trusted" were collapsed onto one threshold, leaving `isReliable` always true; a score on two components is now shown and marked as estimated on both phone and Watch
    - the component tiles read their status from a quartile split of the point range, which has no neutral case — zero points, meaning "sits on your baseline", landed in the second quartile and was presented as "Below Average" with a warning triangle. Status now describes the component's effect on readiness, with a neutral case, and strength is measured against each component's own headroom
    - the activity tile branched into `ActivityStatus`, which describes the size of the load rather than its effect, so three tiles spoke about effect and the fourth about load in one row
    - the card gained an explanation sheet: what the score is built from, what 50 means, where the baseline comes from, and that the figures are indicative rather than a diagnosis. The level label moved under the chart so it reads together with the value
    - colour for a score was derived by four copies of a quartile split, none of which knew about the five statuses the label used — a tile could show a yellow pill beside a mint word for the same number. Thresholds now live once, in `TrainingComponentScore.statusBands`
    - activity load range made symmetric so a full set of components maps to `50 + sum of points`; it read 27 where the tiles summed to -25, because negative headroom was 55 against 50 positive
    - a night with no sleep but heart rate throughout scores as zero sleep rather than as missing data, and a recording that stopped mid-night drops the component instead of reading as a short night — `NightMeasurementResolver` decides which of the three happened
    - the explanation screen is the app's own card stack rather than a system `Form`, and its wash runs under the navigation bar; stopping it at the safe area left a black band no toolbar modifier could fix
    - the widget asks for an hourly re-read and a background task wakes the app on its own schedule, so a stale score no longer waits for the app to be opened by hand

### IOS-00188 The scan key moves to the server, and the first scan of the day is free
    - branch: `dev/IOS-00188/IOS-00188` (from develop)
    - every user had to paste their own Anthropic key before they could scan anything, which made the feature unreachable for anyone who is not a developer. The key now lives in Google Secret Manager and is mounted into a Cloud Function at deploy time; the phone sends the photo and an identity token and never sees a key, so the whole key-entry screen, its Keychain client and the Developer Settings row are gone
    - the prompt, the output schema and the API call moved to `firebase/functions/` with them. Leaving the Swift copies behind would have meant two prompts drifting apart — which had already happened: `PLANS/scan-eval/prompt_final.txt` was three sections behind `ClaudePrompt.swift`, so the harness had been scoring a prompt nobody shipped. One copy now, in the function, and `apply_to_function.py` publishes to it
    - a free account gets one board scan and three training-note cues per day, counted per account in `scanQuota/{uid}` against a day that the server resolves in Europe/Warsaw — a device clock set to another zone would otherwise hand out extra days. The allowance is reserved before the model is called and released when the call fails, so an outage on our side never costs the user their free scan
    - a global daily ceiling fails the request before the API is reached, so a viral morning or a retry loop cannot empty the account overnight. Credit running out upstream (402) is logged for us and reads to the user as a temporary outage: the state of the account behind the app is not their problem
    - the three parsing backends stayed as they were and travel as a mode on the request, so switching them in settings still compares the three prompts; `WorkoutParsingStrategyFactory` keeps its seam for an on-device backend
    - training notes went the same way — warm-up and cool-down are built from workout and exercise names only, with the wording owned by the function, so a rebuilt request cannot turn the shared key into a general-purpose assistant

### IOS-00189 Compare scan models on a real board
    - branch: `dev/IOS-00189/IOS-00189` (from the IOS-00188 head, which develop has not taken yet)
    - picking a model for each plan tier is a cost decision worth twenty times the scan price, and nothing in the repository could answer it: the fixtures in `PLANS/scan-eval/` cover prompts, not models, and a gym whiteboard in bad light is the case that decides it
    - a scan may now name its model, and the function honours that only where `ALLOW_MODEL_OVERRIDE` is set — a file that exists for development alone, so production answers with the pinned model however the request was built
    - the name is checked against an allowlist rather than passed through, because a caller that can name any string can name the most expensive model there is
    - the debug build gets a picker beside the backend one, so the same board can be read by Haiku, Sonnet and Opus in a row and the cost of each compared from the function log
    - nothing ships: the picker lives behind `#if DEBUG` and the override behind an environment flag, and a release build has neither

### IOS-00190 A scan failure says whether trying again can help
    - branch: `dev/IOS-00190/IOS-00190` (from develop)
    - every failure of a scan ended in the same Retry button, including the ones where the request itself was wrong — a button that fails the same way on every tap. The function now maps a 4xx from the model to `upstream-rejected`, the phone decodes it as `invalidRequest`, and the catch-all failure is split into a rejected request, a refusal and an unexpected reply: the first two lead to manual entry, and Retry stays only where repeating can succeed
    - the thinking setting is chosen per model rather than sent as one value: only Sonnet 5.5 accepts `between_tools`, Haiku takes `disabled` and Opus cannot turn it off
    - warm-up and cool-down cues were two parallel requests, so a plan missing both cost two units of the daily allowance and could half-fail. `proposedNotes` asks for both in one reply, carried by `TrainingNotes`; the allowance is raised to 6 now that one tap costs one unit
    - the preview sends no length, because nobody picked one there: the model chooses, held to 5-20 minutes for a warm-up and 3-15 for a cool-down. Notes are written with Haiku
    - on failure the user reads the proxy's localized message instead of the developer text, with Polish copy for the four new messages
    - the scan system prompt is no longer cached: writing it costs 25% more and nothing reads it below roughly 70 scans a day
    - Generate on the workout preview uses `.glassProminent`, matching the invitation row's primary button — the plain glass pill looked disabled
    - debug builds carry their own icon, the regular one under a white DEV ribbon (`AppIconDev`, source in `Design/AppIcon/AppIcon-dev-master.svg`), so a development install is told apart from a release one on the home screen; Release keeps `AppIcon`

### IOS-00191 The app speaks German, French, Spanish and Italian
    - branch: `dev/IOS-00191/IOS-00191` (from develop)
    - the app shipped in English and Polish only, while most of its European audience reads neither: German is the most common mother tongue in the EU, France is the largest CrossFit market in Europe, and Spain and Italy pair many boxes with weaker English. The four languages are added to every String Catalog in use — the app, the shared models, the Watch app and GymRoom — one commit per language
    - keys marked `shouldTranslate: false` and keys Xcode reports as stale are left alone; a stale key is no longer read by any code
    - format specifiers are checked against the source for every entry before a catalog is written, so a translation can reorder words but never drop or retype a placeholder
    - training shorthand stays as athletes write it on the board (AMRAP, EMOM, WOD, Rx, PR)
    - warm-up and cool-down cues need no change: the server already writes in the language the app sends, and that language follows the app's own localization

### IOS-00192 Basic and Pro: the offer after the free period, two trial strategies
    - branch: `dev/IOS-00192/IOS-00192` (from develop)
    - the app had three tiers switched by hand and no way to sell any of them. The plan is two tiers: everything is open for 14 days, then recording stays free and depth (older workouts and plans, statistics) needs Pro
    - two trial strategies behind one switch, so a storefront can be moved from one to the other without touching a screen: the app counts the days and nobody enters a card, or the App Store runs an introductory offer
    - purchases go through `SubscriptionClient`; today it answers from a mock, and the StoreKit implementation sits next to it for the day the products exist in App Store Connect
    - the offer screen is its own feature, opened from the tier menu for now, so the lock on a fourth workout or a blurred chart can present the same screen later
    - Elite is gone: two tiers are what the offer sells, and a card asking a fresh Pro buyer to "Go Elite" was the first thing they saw. Everything Elite opened now needs Pro, and a device that stored `elite` reads it as Pro
    - Basic opens the three most recent workouts and plans; older ones stay in the list, blurred under a lock, below one pinned banner that counts them and opens the offer. A button on every card read as nagging, so the cards carry the lock alone
    - everything that sells Pro is gold and never follows the readiness colour: a lock should look the same on a good day and a bad one
    - a personal record stays free; the progress chart and the history older than the newest entry need Pro, and the newest entry stays open so a mistyped result can still be deleted
    - the readiness trend popup uses the opaque container of the health metrics trend; on material the zone bands showed through the text
    - what each tier opens is one table (`ProFeature`, `SubscriptionTier.opens`) in SharedModels; no screen keeps its own "needs Pro", and "the three most recent" is a number in that table
    - the stored tier has one writer, `SubscriptionClient`; the offer screen and the developer menu ask it, and the app asks it on launch. Screens still read the stored tier, so they react at once
    - every locked surface goes through `.proLocked` and `ProGold`; four hand-made locks and three copies of the gradient are gone
    - the widget and the Watch showed readiness to everyone: they only display what the iPhone sends, and the iPhone sent it from two places without looking at the tier. `ReadinessBroadcaster` is now the only sender; under Basic it sends a lock that replaces the last score, and a tier change sends again

### IOS-00193 The catalog knows the sled and the sandbag
    - branch: `dev/IOS-00193/IOS-00193` (from develop)
    - a run-and-stations race session scanned with three stations falling into "unknown": Sled Push, Sled Pull and Sandbag Lunges. The other five stations already resolved
    - the sled is two movements of its own, each always loaded; the sandbag is an implement, so "Sandbag Lunges" is lunges done with a sandbag rather than a ninth kind of lunge
    - "Sandbag Carry" was filed under Bear Hug Carry, which is a different carry; it is now its own movement and the alias is gone from the bear hug
    - a hand-typed "1000m SkiErg" resolves through the distance suffix, like a run or a row
    - catalog version 10, so the re-match job replays the unknowns already stored
    - the board reader took "8 rounds for time: 1 km run + station" for strength and for eight rounds of everything; it now reads one For Time block with the run written before each station
    - the scan form asks for what is on the board first and for the judgments last: a transcription, then format, times and movements, then rounds, kind and activity. The model fills the form top to bottom, so its conclusions now follow its evidence
    - coach shorthand is expanded (BBJ, FC, SB, WB and friends), and a movement name never carries the list marker, the distance or the load
    - a For Time without a cap blocked Save and sent the user to the editor; the app could always store one, so the review card now asks for an OK instead
    - a long plan did not fit a QR code. Identifiers were over half of it and the receiver throws them away, so the QR code leaves them out and the reader mints new ones. Team plans keep the full envelope, which older builds still read

### IOS-00194 Fitness Run: the run is written once, the stations are the list
    - branch: `dev/IOS-00194/IOS-00194` (from develop)
    - a run-and-stations race was a For Time block of 16 movements, the same run repeated before every station: a long plan, a wall of fields in the summary, a dense QR code
    - the block stays For Time and gains an optional `fitnessRun` (the run done before every station), next to `interval`; blocks without it are untouched and stored plans keep working
    - scan: the form has a run-before-each-station field and the reader lists the stations only. The app names the form it reads; a build that names none gets the run written out before every station by the proxy, so older builds lose nothing
    - plan: one line for the run above numbered stations, and the totals under them
    - summary: the run is one result row holding the whole distance, so it is stored once and counted. Rows read as text and only the tapped row shows its fields; the plan appears only where the result differs. The time wheels reach 240 minutes for these blocks
    - editor: a "run before every station" switch with its distance, For Time only
    - editor, every block type: a grip to drag a movement onto another row, and move up / move down in the row menu. The reducer already handled `exerciseMoved`; the view never sent it
    - the block's text snapshot names the run, which is what the live session and the Watch show
    - unfinished: a fitness run offers completed / not finished even without a cap. Not finished asks for the stations done with the same stepper every other block uses; the station the athlete stopped on is the one row that asks how much of it was done, the rows after it hold nothing, and the run row counts one run per station reached. Stored as rounds plus loose work, so the team board already ranks it below every finisher
    - the counter starts one station short of the end: counting from zero emptied every row on the flip, typed values included
    - not done: the time at which an unfinished run stopped, a per-run split time, a dedicated live-session screen that walks station by station, and a score line that says "stations" instead of "rds"

### IOS-00195 A plan's QR code is a link: it opens the app, or the App Store (planned)
    - branch: not created yet
    - today the QR code holds the bare payload, so only our own scanner can read it; the phone's camera shows a string
    - the code carries an address with the plan after it. With the app installed the camera opens it straight on the import; without it a small page sends the visitor to the App Store
    - the plan rides in the fragment of the address, which is never sent to a server, so it stays between the two phones
    - needs: a domain or Firebase Hosting, the landing page, the app-site association file, and the Associated Domains entitlement
    - a new envelope version, since older builds cannot read an address; the address costs about 30 characters of the code
    - someone who installs the app from the page scans the code again: the App Store hands nothing to a fresh install
    - the same address would let a plan travel as a link in a message
    - worth doing just before the App Store release: there is no download address before that

### IOS-00196 An open ladder counts its own reps
    - branch: `dev/IOS-00196/IOS-00196` (from develop)
    - "AMRAP 15': 1-2-3-4-5-6-…" came out of the scan with the ladder in a note, so the summary showed an empty field per movement and left the athlete to add up every round by hand
    - a block gains an optional `openLadder` (first rung and step), next to `fitnessRun`; a closed ladder like 21-15-9 stays where it was
    - scan: the form has a `repSchemeContinues` flag, and the reader keeps the ladder out of the notes. A build below form 3 gets it back as a note, which is what it always received
    - scan: one line of the board is one movement — "burpee box jump" was read as burpees and box jumps
    - summary: the two counters of an AMRAP write every movement's reps, the whole rounds in full and the round in progress in board order. The loose-reps counter names its round and stops one short of a whole one; each row says where its number came from
    - plan: the ladder is a quiet label beside the type and the cap, "AMRAP · 15 min · 1-2-3-4-5-6…", the way a closed ladder already reads; the fitness run moved to the same place and lost its blue bar
    - the reader fills the ladder field on one scan and writes the ladder into the notes on the next, so the proxy enforces it: an open ladder found in the notes of a block without numbers becomes the ladder, and a note quoting it is dropped
    - not done: the editor cannot set an open ladder by hand, and a ladder that starts descending and continues is read but untested

### IOS-00197 App Review — each app asks only for the background modes it uses
    - branch: `dev/IOS-00197/IOS-00197` (from develop)
    - a background mode nothing uses is a rejection under guideline 2.5.4, and each of the two apps declared one
    - iPhone: `bluetooth-peripheral` is gone, left over from the join-flow prototype
    - the iPhone is a central on every Bluetooth path: it scans for the iPad, connects, writes heart rate, and takes the class end and the recap as notifications
    - the heart-rate strap is a central connection too, and the Watch arrives over HealthKit mirroring, not Bluetooth
    - GymRoom: `bluetooth-central` is gone, because the iPad only advertises and never scans
    - the only `CBPeripheralManager` lives in `PeerMirrorBLEHostSession`, which GymRoom alone starts
    - the only two centrals are created by `startBrowsing` and by HealthHub, and GymRoom reaches neither
    - kept on the iPhone: `fetch` (readiness refresh), `bluetooth-central` (strap and iPad), `location` (outdoor route)
    - kept on the iPad: `bluetooth-peripheral` (the class and the heart rate coming in)
    - each kept mode says what it is for in one formula, "Background mode: `name` — why", as a comment in both `Info.plist` files and on the type that uses it
    - the types that carry the formula: `ReadinessRefreshScheduler`, `DefaultCentralManager`, `PeerMirrorBLEPeerSession`, `WorkoutRouteRecorder`, `PeerMirrorBLEHostSession`
    - `DefaultCentralManager` had no type description and gained one
    - comments in English: `DefaultCentralManager` and `PeerMirrorBLEPeerSession`, each with its two delegate extensions
    - a stale comment corrected: subscribing to the heart-rate characteristic is not only a presence marker, it is also how the class end and the recap reach the iPhone
    - ticket numbers left the comments of `DefaultCentralManager` and its delegate, and a commented-out `connectedPeripheral` property is deleted
    - every Swift file changed in comments only: no line of code moved
    - not done: a device check with the app in the background, with the strap and with the Watch as the source, on the iPhone and on the iPad
    - not done: the review notes for App Store Connect and the Polish comments of `PeerMirrorBLEHostSession`; the deprecated `NSBluetoothPeripheralUsageDescription` key was removed in IOS-00198

### IOS-00198 App Review — every prompt speaks the user's language, and AI asks before it sends
    - branch: `dev/IOS-00198/IOS-00198` (from develop)
    - the three apps ship in six languages, yet each permission prompt existed in one: Polish on the iPhone and the iPad, English and Polish mixed on the Watch
    - each app gains an `InfoPlist.xcstrings` with every prompt in en, pl, de, es, fr and it: five prompts on the iPhone, three on the Watch, one on the iPad
    - the base value of every prompt is English now, as the development language is; the Polish wording that shipped became the Polish translation
    - the Watch no longer calls the app "Workout Mirror" in its two Health prompts
    - the iPhone Bluetooth prompt names both uses, the heart-rate strap and the coach's iPad; it only named the iPad
    - `NSBluetoothPeripheralUsageDescription` is gone from the iPhone: deprecated since iOS 13 and read by nothing
    - Polish gained the strings it lacked: fifteen on the iPhone and five on the Watch
    - checked and left alone: the widget reads the iPhone catalog, so its strings are already translated
    - a plan photo and a plan's text reach Anthropic through our function, and nothing said so or asked: the app now asks once, before the first one leaves the phone
    - the consent is one stored switch, `aiProcessingConsent`, read by the scan, by both "Generate" buttons and by the settings
    - scan: `startParsing` is the single gate, so the camera, the library, Continue and Retry all pass it; declining with a photo in hand returns to the start, and "Add plan manually" stays
    - warm-up and cool-down: the plan preview and the session editor ask the same question before generating, and the editor resumes the one that was tapped
    - each alert lives in its feature's `+AlertState` extension, as every other alert in the app; `ScanPlanFeature` gained that file
    - the alert names Anthropic, says what goes there, and says that we keep no copy and send no name or account
    - settings: an "AI features" section with the switch that takes the consent back, and a footer saying what is sent
    - the camera prompt says that an AI service reads the photographed plan
    - the eight new strings are in all six languages
    - checked and left alone: the settings footer about personal data is true, height, weight and heart rate do stay on the device
    - not done: a run on a device in each language, to see the prompts and the consent as the system shows them
    - not done: the privacy policy that names Anthropic; the privacy manifest was added in IOS-00199

### IOS-00199 App Review — each app declares what it collects and which system APIs it reads
    - branch: `dev/IOS-00199/IOS-00199` (from develop)
    - no target had a `PrivacyInfo.xcprivacy`, and an upload without one is rejected before a person looks at it
    - iPhone, Watch, iPad and the widget each gain a manifest; none of them tracks, and none names a tracking domain
    - iPhone, collected and linked to the account: the account id, the display name, fitness results, active energy when the member shares it, and published plans — all of it Team data in Firestore
    - iPhone, collected and not linked: the plan photo that goes to the AI service
    - UserDefaults is declared everywhere: the app's own settings (CA92.1), and the app group the iPhone and the widget share for readiness (1C8F.1)
    - the Watch also declares file timestamps inside its own container (C617.1): the debug log files are aged by date
    - the local packages need no manifest of their own, they are linked into the apps; Firebase, TCA, Sharing and GRDB ship theirs
    - checked and left out: boot time, disk space and active keyboards are read nowhere; crash data is declared by Crashlytics itself
    - checked in the project file: each manifest's folder belongs to one target and is excepted nowhere, so each app bundles its own
    - not done: Xcode's privacy report from an archive, to see the four manifests merged with the libraries'
    - not done: the App Store Connect privacy answers, which must say the same as these files

### IOS-00200 App Review — no screen promises what is not there
    - branch: `dev/IOS-00200/IOS-00200` (from develop)
    - a reviewer rejects a build that shows unfinished features, and three places did
    - settings: the "Developer" section is "Support" now, its row is "Diagnostics", and the footer no longer speaks of API keys the app stopped holding
    - the screen behind that row is titled "Diagnostics"; it only ever sent a diagnostics bundle, so nothing in it changed
    - Team: the Private / Public filter left the toolbar, because Public led to a "Coming Soon" board; private groups are the whole screen
    - plan history: Select and Compare left the toolbar, because Compare opened a "coming soon" board
    - both hidden entries keep their code, one comment each says what brings them back
    - two new strings, "Support" and the footer, in all six languages
    - not done: the old strings "Developer", "Developer tools" and the API-keys footer still sit in the catalog as unused entries
    - not done: a look at both screens on a device, to see the toolbars with one item fewer

### IOS-00201 App Review — the export-compliance answer and the category live in the project
    - branch: `dev/IOS-00201/IOS-00201` (from develop)
    - no target answered the encryption question, so App Store Connect would ask it by hand on every upload
    - iPhone, Watch and iPad declare `ITSAppUsesNonExemptEncryption = NO`: the code holds no cryptography of its own, only HTTPS through the system and Firebase
    - the widget needs no answer of its own, the question is read from the app that carries it
    - iPhone and iPad name their category, Health & Fitness; the iPhone had the key with an empty value, the iPad had none
    - both settings sit in the build settings next to the other `INFOPLIST_KEY_` entries, in both configurations
    - not done: a copyright line, which needs the name that should stand behind the app
    - not done: the category in App Store Connect, which is chosen there and not read from this key

### IOS-00202 App Review — a member can erase their cloud data, and privacy has one screen
    - branch: `dev/IOS-00202/IOS-00202` (from develop)
    - the app opens an anonymous account and keeps Team data under it, and nothing in the app could remove it
    - a new callable, `deleteMyData`, erases everything under the caller's account and then the account; it runs with admin rights, because the rules let a member delete only their own documents and the scan allowance cannot be written from a phone
    - per group: the member's results on every day, their membership and the invites they created go; the member count drops with them
    - a group with nobody else in it is deleted whole; an owner with company hands the group to whoever has been a member longest
    - a published plan stays with its group and loses the author's name and id, on the plan and on the group's last-plan line
    - invites the account scanned without joining go too, then the scan allowance, then the account
    - every step is safe to repeat, so a run that failed halfway is finished by asking again; the account goes last, because without it there is no asking again
    - phone: `ScanProxyClient` gains the call, `TeamClient` gains `deleteMyData`, and after the server answers the phone signs out and blanks the account id stored in the profile
    - settings: one row, "Privacy & data", opens a screen of its own that holds the AI consent, the diagnostics bundle and the erase; the main settings no longer carry three sections for them
    - that screen is a child feature, `PrivacySettingsFeature`, so `PersonSettingsFeature` is back to the profile and the heart-rate settings
    - the erase is a destructive button with a confirmation that says what goes and what stays, a spinner while the server works, and an alert for either outcome
    - the three alerts live in the `PrivacySettingsFeature+AlertState` extension
    - a failed erase speaks of the erase: the alert borrowed the scan's error copy and told the member their scan did not go through
    - the AI switch reads "Board scan and warm-ups with AI" and its footer says what turning it off does; "Send plans to Anthropic" read like an order to send
    - the AI switch has a tint: without one its on state was a white pill with no visible knob
    - switching the AI consent off asks first, and says that scanning still works and only asks again; the switch stays on until the answer
    - leaving a group now takes the member's results along; until now it removed the membership and left every result in the group under their name
    - the unused `users/{uid}` rule is gone from `firestore.rules`: no code reads or writes that collection
    - sixteen new strings in all six languages
    - the function is deployed to the development project
    - done later: the function is deployed to the production project, and the production Firestore rules match the repo; the development rules were not checked
    - not done: a run on a device against the deployed function, as a sole member, as an owner with company, and as a plain member
    - not done: removing a member as the owner still leaves that member's results in the group
    - not done: the local Firestore cache still holds the old groups until the app restarts

### IOS-00203 Launch — a database that cannot open says so instead of killing the app
    - branch: `dev/IOS-00203/IOS-00203` (from develop)
    - the iPhone and the iPad both answered a failed database bootstrap with `fatalError`: twenty migrations run at launch, and one failing meant an app that died on every start, for a reviewer as much as for a member
    - both apps keep the failure and show `DatabaseFailureView` in place of the whole app: what happened, that closing and reopening is the first thing to try, and the technical description in small print for whoever is asked for help
    - the view is one file, a member of both targets, as the widget already borrows files from the iPhone folder; each app passes its own message
    - the iPhone's message adds that workouts in the Health app are safe; the iPad has none to speak of
    - the iPad builds its store only when the database opened, because its reducers reach for it at once
    - the failure is a plain `let` on the `App`, read once at launch; no state is kept in a view
    - no "reset my data" button and no "try again": the first erases everything on one tap, the second cannot work, a database registers once per launch
    - the usage example on `bootstrapDatabase()` no longer teaches `fatalError`
    - two new strings per app, in all six languages
    - seen on the iPhone simulator with the bootstrap made to throw for one run: the screen shows, the app stays up, and the launch tasks behind it do not bring it down
    - not done: the same look on the iPad, which shares the view but was only built
    - not done: the Watch and the widget open no database, so they needed nothing

### IOS-00204 Activity Details — a workout whose plan is gone can be re-linked
    - branch: `dev/IOS-00204/IOS-00204` (from develop)
    - a workout keeps the id of the plan it was done with; when that plan left the local database, "Fill in results" and "Edit results" did nothing and said nothing
    - seen on a device: the linked plan was not among the thirty-two plans in the database
    - one way a plan left: downloading a republished Team plan deleted the old copy and saved the new one under a fresh id; the new copy now keeps the id of the one it replaces, so workouts linked to it stay linked
    - a workout that is already orphaned opens the plan picker instead of nothing, and the plan picked there is linked to it
    - results that were already entered travel to the picked plan, so re-linking does not ask for them twice
    - the four actions for a loaded and a failed summary are one, `summaryLoaded`, carrying a `Result`; the two flows differed only in whether results came along
    - a failed load is reported with `reportIssue`; until now both failures were swallowed
    - opening the results is a private method of the reducer, `openResultsEntry`; the view action it replaced was sent by no view
    - `RecapMapLoad` left the middle of `State` for a file of its own, with a doc comment on every case
    - not done: a build and a run on a device of any of this
    - not done: entered results are paired with the picked plan's blocks by position only, so a plan with different blocks shows them under the wrong blocks, and on a Team plan sends them to the group board
    - not done: the picker opens without saying why, and a failed load still shows the member nothing
    - not done: removing a plan by hand in Plans still orphans the workouts linked to it
    - not done: the download still deletes the old copy and saves the new one in two steps; a save that fails in between leaves no copy

### IOS-00205 Heart rate strap — the saved workout reads every reading, and the setup screens around it
    - branch: `dev/IOS-00205/IOS-00205` (from develop)
    - a strap workout showed three dots on the minute chart, a wrong time in zones and no hrTSS, while the summary shown right after the workout was fine
    - seen on a device: HealthKit keeps a strap's readings packed into a few series samples (three samples holding 487 readings), and the plain sample query returned only each pack's average
    - `HealthKitQueryBuilder.fetchHeartRateSamples` asks with the series query and returns one reading per sample, kept to the workout's interval and sorted; the first pack no longer falls out for starting two seconds before the workout
    - `WorkoutSummaryLoader.heartRateSamples` reads through the same function, so the packs are opened in one place
    - seen on a device after the change: seven bars for a six-minute workout, the peak on the chart equal to the peak on the tile, time in zones equal to the workout's length
    - Watch workouts were not packed and read as before
    - minute chart: the selected minute's label was a black box on the time labels; a material has nothing to blur inside a chart annotation, so it has a plain background now, sits at the top beside the rule and stays inside the plot
    - workout setup, ready step: the white "START" on glass was invisible in light mode; the step shows the picked workout's icon tile, one line with the sensor and its state, and a prominent Start button
    - `ConfigurationFeature.State.isSelectedDeviceReady` answers for the Watch and the strap, and says nothing for sources this screen cannot see
    - Bluetooth devices: the close button carried glass twice, once from the toolbar and once from its own style
    - Bluetooth devices: a row took a tap on its text only, so a tap beside the name did nothing and the scan kept spinning; the whole row takes it now
    - the list reads "connected" and "connecting" from state, not from `CBPeripheral.state`, which the view cannot observe
    - a connect that gets no answer in fifteen seconds is given up; CoreBluetooth never gives up by itself
    - a sensor whose setup ends without a heart-rate subscription still refreshes the lists
    - a scan that ends on its own clears the scanning indicator
    - each change was read by a second reviewer before it was called done; the Bluetooth reducer went through three rounds
    - not done: a build and a run of the last version of the ready step and of the Bluetooth list
    - not done: the activity list now reads thousands of readings per strap workout for every workout of the last 28 days, and the details screen runs the query three times; the result wants a cache per workout
    - not done: HR Recovery still reads with the plain query, so it can be wrong or empty for a strap workout
    - not done: the strap dropped its link for two minutes mid-workout, and the same shows as "sensor stale" in GymRoom; the cause is not known
    - not done: the Watch's state on the ready step is read once, when the setup opens
    - not done: closing the Bluetooth sheet does not cancel a connect that is still pending

### IOS-00206 Paused workout — effort points stand still and the GymRoom tile says why
    - branch: `dev/IOS-00206/IOS-00206` (from develop)
    - seen in a class: an athlete paused by accident and kept training; her tile looked live, her calories stood still and her points kept growing
    - the calories stood still because HealthKit freezes active energy in a pause; the points grew because the counter looked at heart rate only and never asked about the pause
    - the Watch and the iPhone credit no effort points while the workout is paused
    - a resume does not credit the pause afterwards: the Watch clears its last sample date, the iPhone skips the credit of the first sample after the resume
    - `setIntervalTimerPaused` is `setWorkoutPaused` now; it records the pause in `LiveSessionFeature.State` and still forwards it to the interval timer
    - `HRSamplePayload` carries an optional `isPaused`; an older iPhone sends none and an older iPad ignores it
    - the iPhone tells the class at once: a pause or a resume re-sends the last sample with the new flag, because a pause can stop the samples
    - the registration payload carries the flag too, and a class joined in the middle of a pause starts with it
    - the iPad keeps the last known flag when a payload brings none, so a short Bluetooth drop does not clear it
    - the tile stays live and shows "Workout paused" in its header, between the avatar and the heart rate; the text shrinks before it can cover them
    - the change was read by a second reviewer in two rounds; the first found the credit after a resume, the flag that might never arrive, the flag lost on reconnect and the badge covering the heart rate
    - the badge is short in Spanish, French and Italian ("En pausa", "En pause", "In pausa"); the pause icon beside it carries the rest
    - seen on devices with a Watch, an iPhone and the iPad: the heart rate stays live during a pause, the badge shows and goes with pause and resume, and the Polish text fits between the avatar and the heart rate
    - one evening the iPhone got no mirrored session from the Watch in five starts, on this build and on the TestFlight one alike; the next morning both worked with the same code
    - the Watch now writes to its log file whether opening the mirroring to the iPhone succeeded, and the error when it did not; until now that error reached the Watch console only

### IOS-00207 Workout logs in release, and a Watch workout that tells the truth when the link or the sensor drops
    - branch: `dev/IOS-00207/IOS-00207` (from develop)
    - one evening the iPhone got no mirrored session from the Watch in five starts; the only evidence was the log files of a debug build, and the TestFlight build of another user had none
    - workout logs are no longer debug-only: a switch in Privacy → Diagnostics turns them on in release, off by default; debug builds always record and show the switch on and disabled
    - logs live in `Application Support/WorkoutLogs`, out of Files.app and of iCloud backup; logs from earlier builds are removed from Documents
    - `WorkoutLogStore` names, lists and prunes the files (seven days, ten workout files and three idle files per device); `WorkoutLogClient` is the TCA dependency over it
    - every change to the set of files goes through the `WorkoutFileLogger` actor, which alone knows the file being written; the first review found a prune that could delete that file
    - lines logged before a workout go to a small idle file, so app launches cannot push workout logs out of the limit
    - the diagnostics archive carries a `logs/` folder while recording is on; the unzipped copy and older archives are removed
    - switching recording off deletes the logs on the iPhone and on the Watch and cancels queued transfers
    - the switch reaches the Watch in the application context, merged with the readiness keys instead of replacing them
    - the Watch seals a workout's file before sending it, sends it once with its own name, and deletes it when the system confirms delivery
    - file writes use the throwing `FileHandle` calls; the old ones raise on a full disk and would crash a release build
    - debug builds trace every heart-rate reading at five stages, from the Watch's sensor to the iPhone's screen, with millisecond times; release keeps one line per thirty seconds, now with the number of readings
    - the trace showed the Watch reports every five seconds and reaches its own screen in a millisecond, and that the iPhone processed every reading twice
    - the iPhone's session screen had kept its own subscription to the metrics beside the one the session feeds it; the older one is gone
    - the countdown started before the session knew whether a Watch leads, so the iPhone never really waited for the Watch; it starts undecided now and waits up to fifteen seconds for the mirrored session
    - a mirrored session that arrives after that wait is still attached: the plan link is written and the Watch gets the max heart rate
    - the countdown's 100 ms timer never stopped and sent ten empty actions a second for the whole workout; it ends with the countdown
    - a workout ended on the Watch no longer reads as an outage in the log, and a tick queued at the end is not sent into a closed channel
    - no reading from the Watch for fifteen seconds greys the heart rate on the iPhone with "Adjust your Apple Watch"; three clock ticks the Watch did not take raise the existing lost-connection banner within seconds, and one tick in ten keeps probing for its return
    - the Watch greys its own heart when its sensor is silent, and shows a small mark when the iPhone is out of reach; its reading stays live then
    - effort points with a Watch: the Watch sends its running time per zone with every reading and the iPhone merges it, so readings the iPhone never received still count; what the iPhone counted before the Watch had a max heart rate is added, not replaced
    - with a strap the iPhone still counts by itself; a strap keeps nothing when nobody listens
    - an unused twin of `processReceivedWatchData` left `HKWorkoutSessionDelegate`
    - each part was read by a second reviewer before it was called done, most of them twice
    - seen on devices: logs in the new folder, the Watch's file arriving once under its own name, pause and both ways of ending, the trace, the link dropping and returning after walking away
    - not done: a build and a run of the stale heart rate, the lost-link detection by ticks and the merged effort points
    - not done: GymRoom still logs in debug only and has no screen for the switch
    - not done: a workout ended on the Watch while the iPhone is out of reach loses the points after the last payload that arrived
    - not done: the Live Activity still shows the last heart rate as live when readings stop
    - not done: `startWatchApp` that never answers leaves the waiting screen up; the fifteen seconds start only after it answers
    - done in IOS-00199: the app's privacy manifest lists health data as collected; the Watch and GymRoom manifests list nothing collected

### IOS-00208 Watch asks "Still training?" when a paused workout's heart rate says so
    - branch: `dev/IOS-00208/IOS-00208` (from develop)
    - seen in a class: an athlete paused by accident and kept training, and nothing on her wrist told her
    - a timer alone cannot tell a rest from a mistake, so the Watch reads how the heart-rate zones behave after the pause
    - a heart at rest keeps falling, zone after zone; one still working holds its zone or climbs
    - `PauseActivityDetector` in SharedModels holds the whole rule as a value type with three answers: undecided, resting, still training
    - a climb above the lowest zone counts after fifteen seconds; a zone that holds counts after sixty seconds in the three upper zones, 105 in fat burning and 120 in recovery
    - falling and resting never ask; after a real rest only a climb of two zones asks, because one zone up is standing or walking
    - no single reading decides: a fall, a climb and the first yardstick each need a second reading, and a gap of twenty seconds starts the clocks again
    - the Watch shows the question with Resume and OK over the workout; OK silences it for that pause, and left alone it taps the wrist every two minutes
    - no question without a max heart rate, and none when the iPhone leads the workout
    - the question is withdrawn when the heart rate reaches rest, and when the workout resumes or ends
    - the rule was read by a second reviewer in four rounds and replayed on fifteen scenarios, two of them real pauses; the rounds found a question after standing up for water and one raised by a single low reading
    - not done: a build of the Watch app and a run on a wrist; only the SharedModels package was built, by the commit hook
    - not done: the thresholds are estimates and have seen no real workout
    - not done: a wrong reading at the very moment of the pause, and a short overshoot after stopping that crosses a zone for fifteen seconds, can still raise the question

### IOS-00209 The server counts scans and notes per day, and a new day resets both allowances
    - branch: `dev/IOS-00209/IOS-00209` (from develop)
    - asked after the 0.9.6 release: how many boards were scanned, and nothing kept the answer past midnight
    - the model's console counts tokens, not calls, and mixes scans with training notes; `scanQuota` forgets every day
    - `scanStats/{day}` is one sheet per day in Europe/Warsaw time, written by the functions only and closed to the app
    - it holds successful scans and notes, the accounts that got an answer that day, tokens in and out for each feature, and calls turned away by the allowance
    - a call is written down after the model answered, so a failed one never appears; a lost tally is logged and never fails the scan
    - the sheet holds no account id; the account's own quota row remembers the day it was last counted
    - one moment is taken when the allowance is reserved and used for the tally and the refund, so a call that crosses midnight stays on the day it was charged to
    - fixed on the way: the quota row was merged, so on a new day only the counter used first was reset; two scans yesterday and a note first today refused every scan today
    - a second reviewer replayed the two-day example on the real `reserve`, both orders and a refund after a failed first call
    - done later: deployed to the production project
    - not done: the last two edits after the review (the refund's clock, the guard against an older call overwriting a newer day) were checked for syntax only
    - not done: tokens in leave out cached input; right while caching is off
    - not done: truncated and refused replies are billed by the model and not counted, so the sheet shows use, not spend
    - not done: every call turned away costs one write, and App Check is off

### IOS-00210 The summary counts an unfinished WOD the way it was done
    - branch: `dev/IOS-00210/IOS-00210` (from develop)
    - seen after a class: a For Time with no rounds, cut by the cap at rep 131, took 131 taps and a sum done in the head
    - the two counters stepped by one, had no ceiling, and read every block as rounds plus reps
    - a block done once, top to bottom, now asks for the movements finished and the reps of the one in progress
    - that is only another way to say the same loose reps: the stored score stays zero rounds plus the total, so the team board and the database are untouched
    - a block with planned rounds stops at one round short of the plan, a flat round at one rep short of its size, a 21-15-9 at one rep short of its rung
    - the reps counter shows what it counts up to and offers a step of ten, or fifty from two hundred up; a count under twenty keeps the single step
    - the reducer picks the layout from the plan's type, rounds, rep scheme and cap; the view sends the same two actions as before
    - the open ladder and the fitness run look and count as they did
    - two previews show all six kinds of block with the board written above each card
    - a second reviewer read the change twice and found a tap at the end of the scale that wiped the reps, and a property cut by mistake; both fixed
    - built for the simulator; no warnings in the changed files
    - not done: the tests were not run, and nothing covers counting by movement, the ceilings or the 21-15-9
    - not done: a result saved above the new ceilings shows as "55 / 50" and drops to the ceiling on the first tap
    - not done: a card saved with rounds on a block without planned rounds opens the old way, and moves to counting by movement once its rounds reach zero
    - not done: a movement in metres or calories gets the same steps as reps
    - not done: no typing a number from the keyboard

### IOS-00211 The stale heart-rate banner names Low Power Mode instead of the fit
    - branch: `dev/IOS-00211/IOS-00211` (from develop)
    - seen in an evening test: with the Watch or the iPhone in Low Power Mode the iPhone said "Adjust your Apple Watch", and the Watch was worn well
    - the banner knew one cause only: no Watch reading for 15 s meant a loose fit
    - Apple's docs say heart rate is still measured during a workout in Low Power Mode, so the banner says readings may be delayed, not that the mode stopped them
    - every heart-rate payload from the Watch now carries whether the Watch is in Low Power Mode; an older Watch sends nothing and the iPhone keeps the old copy
    - the iPhone reads its own mode at the moment the banner appears, through a new `PowerModeClient`
    - order: Watch in Low Power Mode, then iPhone in Low Power Mode, then the fit as before
    - the workout log's STALE line records both modes
    - not done: a Watch that turns the mode on and goes silent at once is not known to be in it; a message sent on the power-state change would close that
    - done in IOS-00230: translated into German, Spanish, French and Italian
    - not done: the strap path, the Watch's own grey heart and the Live Activity are unchanged

### IOS-00212 The author of a team plan no longer sees "Plan changed" right after publishing it
    - branch: `dev/IOS-00212/IOS-00212` (from develop)
    - seen on the group screen: the author published today's plan and got the orange "Plan changed" with the download arrow
    - the badge compared the publish time with the date of the local copy; the author's copy is their own plan, dated when they created it, so it always looked older
    - the badge is now never shown to the author: their plan is the source
    - after a download the screen takes the new download time, so the badge goes at once instead of on the next visit
    - publishing links the author's plan as the group copy before sending it, so the group screen never catches the plan without its copy and offers the download again
    - a failed publish puts the author's plan back as it was, so a later group plan cannot replace it as a stale copy
    - a second reviewer read the badge change and found the publish order fixed above; the reorder itself was not reviewed again
    - not done: the publish time comes from the author's clock, so a clock ahead of the member's can still show the badge after a download; keeping the plan's publish time on the copy would close it
    - not done: an author who republishes from a second device is not told the copy on the first one is behind
    - not done: built and tried on a device

### IOS-00213 A timed set in the summary opens empty, ready for the reps done in it
    - branch: `dev/IOS-00213/IOS-00213` (from develop)
    - seen after a class: "5 sets of: 40 s strict HSPU / 20 s rest / 40 s barbell row / 20 s rest" showed 40 in every Reps field of the summary
    - the scan keeps that block as sets with a unit of seconds; the summary copied the 40 into reps and dropped the unit
    - a set planned in seconds, metres or calories now starts empty, so the athlete types what they managed in the window (10, 9, 8, 7, 6)
    - mobility keeps its planned values: it is scored by a tap on Done, and its holds are done as planned
    - sets left blank store no reps instead of "0-0-0-0-0"
    - a strength card with reps but no load now shows its table after Done instead of falling back to the empty card
    - a blank reps cell reads "—" like a blank load, and the heaviest set drops a "× 0"
    - the scan reads "1-1SPU" / "H-SPU" / "1-ISPU" as HSPU; the server needs a deploy for it
    - a wider rule that turned such boards into intervals was tried and dropped: intervals are scored by a single tap and have no rows for the reps of each set
    - two previews show the block open for entry and after Done
    - three reviewers read the change; no faults left in it
    - not done: built and tried on a device
    - partly done: `SetEntry.meters` shows distance sets; a timed set still sits under a Reps header, as there is no seconds unit
    - not done: intervals with both the 40/20 clock and a row per set
    - not done: a set with a load and no reps can still suggest a record

### IOS-00214 A scanned table of timed sets stays set work, and a set's load is typed once
    - branch: `dev/IOS-00214/IOS-00214` (from develop)
    - seen: "5 sets of: 40 s HSPU / 40 s row" was read as conditioning and became an AMRAP with a 15-minute cap and a "Plan: 200" made of seconds
    - sets written in reps or seconds keep the block as strength; the summary's plan total counts reps only
    - the reps field reads "powt." instead of the cut "Powt…"; the column header keeps the full word
    - a load typed in a set flows down to the blank sets below and to those it filled before, and stops at the first set the athlete typed or the plan filled

### IOS-00215 Our own one-tap camera for the board, with the crop already on it
    - branch: `dev/IOS-00215/IOS-00215` (from develop)
    - scanning took too long: Apple's document scanner asked for a shutter, corner fixes, Keep and Save
    - our camera takes the board in one tap or a volume button, flash off, continuous focus, an upright photo near 12 MP
    - the photo goes to the crop step that library photos already used; the sheet opens once the camera is gone
    - Vision's document segmentation finds the board and the crop frame glides onto it; low confidence or a small find keeps the default frame, and a frame the user moved stays
    - the crop screen draws a preview decoded once, and the crop is encoded near-lossless so the upload compresses only once
    - research before the work: binarizing or heavy sharpening helps classic OCR but barely helps a vision model, and erases faint marker
    - views list their properties environment, store, lets, each documented; the rule is in `WorkoutMirrorLive/CLAUDE.md`
    - Apple's scanner is gone
    - reviewers read each step; tried on a device, camera and crop work
    - later, to check: light colour enhancement (background division, mild gamma) only together with a test on 10–20 board photos; it may wash out faint marker
    - not done: a live board outline in the camera, a four-corner crop with perspective correction, several photos in one scan

### IOS-00216 A scanned board can be corrected through a short chat with AI
    - branch: `dev/IOS-00216/IOS-00216` (from develop)
    - server: `refinePlan` restates the change and asks first; a corrected board comes back only after a plain yes, filled by the same board-reading rules as a scan
    - limits: training plans only, six athlete messages per chat, thirty replies a day, counted in `scanStats`; the board rules are cached between turns
    - the app calls `refinePlan` and has its own chat-limit error
    - plan chat: a half sheet with a glass input, tailed bubbles and Apply
    - preview: "Correct with AI" rebuilds the plan; doubts sit in an orange card below it
    - own equipment symbols for kettlebell, sandbag and wall ball
    - server: chat rules for names, waves, warm-ups and yes, a waves example, transcripts in dev only

### IOS-00217 Warm-up and cool-down are one block each, read from the scan and built by the chat
    - branch: `dev/IOS-00217/IOS-00217` (from develop)
    - warm-up and cool-down carry one block, mapped from the scan and shown like a workout block
    - server: form 4, one warm-up and cool-down section in the chat, a side-block guard
    - the editor shows the warm-up and cool-down block read-only, removable after a confirm
    - catalog: abs and warm-up movements, catalog version 11
    - scan screens: Use at the bottom, Reset in the corner, the chat button apart from Save
    - server: the chat hands warm-ups and cool-downs to a small Haiku call (warm-up builder)
    - the cool-down block sits above the stretching in the plan and the editor

### IOS-00218 The plan editor has activation and finisher blocks, and side blocks keep their order
    - branch: `dev/IOS-00218/IOS-00218` (from develop)
    - warm-up and cool-down: a block or notes come first, are kept in the plan and shown in their order
    - plan editor: activation and finisher blocks, drag to reorder, Polish section names, TCA facade
    - server: warm-up and cool-down cues know the activation or finisher block and its order
    - HealthHub: the training note carries the side block
    - plan editor: the AI cue button knows the block and its order

### IOS-00219 The plan chat takes dictation from the microphone
    - branch: `dev/IOS-00219/IOS-00219` (from develop)
    - an on-device dictation client and the microphone permission
    - plan chat: a message can be dictated with the mic and sent while dictating

### IOS-00220 The plan chat and the scan follow the coach's rules, guarded on the server and tested
    - branch: `dev/IOS-00220/IOS-00220` (from develop)
    - plan chat works on its latest proposal; Apply keeps every turn's edits
    - warm-up and cool-down order goes from the builder through the board into the plan
    - scan: printed loads stay out of the rep fields; calories and distances are untouched
    - server: an expert coach persona, the chat proposes side sections, a guard keeps the plan intact
    - scan prompt: complex lifts, per-side pairs, benchmarks, scaled movements and tidy notes
    - server guards: loads only on gear, stricter open ladders, honest warm-up repairs; the chat uses the load guard
    - mapper: a ladder keeps its unit, safe integers, a stricter row heuristic
    - tests: server guards, chat guard, contracts and the scan pipeline; app-side mapper, validator, names, decoding and safe integers
    - CI: a server tests job
    - chat: a clear instruction counts as the confirmation, so the chat proposes at once

### IOS-00221 Heart-rate path logs that show, from the files alone, which hop lost a reading and for how long
    - branch: `dev/IOS-00221/IOS-00221` (from develop)
    - a test with several people could not say whether a heart-rate gap came from the sensor, the Watch send, the iPhone, the Bluetooth link or the iPad; the iPad logged in debug only and several error paths wrote to OSLog alone
    - errors now reach the log files: a failed `start()` on the Watch, a failed delegate callback on the iPhone, a mirrored send that failed or timed out with how long the link had been down, a skipped or failed Bluetooth write, a rejected or undecodable write on the iPad host
    - state changes are logged as edges: the Watch's sensor going silent and returning, the iPhone-to-iPad link connected, lost or timed out on joining, and on the iPad advertising, subscriptions and rejected writes (the first and every 50th; all of them in verbose mode)
    - every log file opens with the app version, the OS and the UTC offset
    - the iPad logger takes the time of the event and writes milliseconds; `PeerMirror` reaches it through `HostDiagnosticsSink`, so the package stays free of app code
    - `AppLifecycleLog` writes the app going inactive, to the background and back, the device locking and unlocking, memory warnings, the thermal state and Low Power Mode
    - verbose logs are a second switch under "Record workout logs" in Diagnostics: on in debug, off in release, sent to the Watch together with the recording switch
    - `HeartRateTrace` is the only entry point of the trace and does nothing while the switch is off, so the normal path pays nothing
    - with the switch on, every reading carries a number: `seq` and `sentAt` in `WorkoutMetrics`, `seq` in `HRSamplePayload`; a reading that arrives without one gets a negative number on the iPhone; empty fields are left out of the JSON, so the normal payload does not change
    - the trace has the stages sensor, sent, rx batch, rx, tx and ui on the Watch, the iPhone and the iPad, with millisecond times, written to the same files as the normal log
    - checked with the compiler in release and in debug, Swift 6: all of `SharedModels` and the Bluetooth files of `PeerMirror`
    - each part (errors, state changes, trace) was read by independent reviewers before it was called done; the fixes after the last review were not read again
    - built and run on the iPhone, the Watch and the iPad: one run with one athlete let every reading be followed by its number across the three devices, and each gap was placed on its hop
    - not done: a run with several people
    - not done: a line per retry of a send, a per-minute summary of the smallest delay per hop, a line telling whether a reading carried a trace
    - done in IOS-00230: "Verbose logs" and its footer are translated
    - not done: the iPad's heart-rate characteristic takes only writes without response, so the iPhone's goodbye (with response) is refused with "Writing is not permitted" and never reaches the iPad; the log shows "goodbye NOT confirmed" after every Leave
    - the run showed the Watch app going silent ten seconds after the link returned and being started again by the system a minute later with no crash report; its recovery then ended the workout, so readings stopped for about a minute
    - the Watch now writes lifecycle lines (active, inactive, background, foreground and the system's relaunch to recover a workout, each stamped with the time of the event, not of the write), and its 30-second heart-rate line, like the iPhone's, carries the memory the app may still use, so the next silence can be read as a sleep, a memory kill or a hang
    - the Watch no longer prints a console line for every one-second clock tick from the iPhone; other events are still printed
    - not done: the cause of that silence is unknown; it needs another run with these lines
    - not done: a debug iPhone with a release Watch makes the Watch trace too, because the iPhone publishes its verbose switch

### IOS-00222 A "max" block asks for one total in its own unit, so a rower's calories can be entered
    - branch: `dev/IOS-00222/IOS-00222` (from develop)
    - seen after a class: the block "Row, max calories" was scored like any AMRAP, with completed rounds and reps in the round, and its field read "reps" under "Rowing"
    - an AMRAP whose movements are all "max" now asks for one total, the mode EMOM and Tabata already use, and the headline reads "267 cal" instead of "267 reps"
    - the field names its unit and stores the number with it ("267 cal"), the way a calorie target always did, so history and analytics see an ordinary calorie result
    - the unit a "max" exercise counts is kept with it: from the scan when the board names calories, metres or seconds, or from the exercise editor; the movement's usual unit (rowing, ski erg, assault bike, bike and any machine count calories) is only the fallback for plans saved before this change
    - the exercise editor has a "Max effort" switch under Target: it hides the value and keeps the unit picker, so "max cal" and "max m" can be set by hand
    - the plan shows "max cal" or "max m" instead of a bare "max"
    - a history card of such a block reads its type as AMRAP instead of Tabata
    - only an AMRAP of nothing but "max" machine work changes: max reps, a block that mixes "max" with a fixed target or with other movements, a For Time block and every other format are unchanged
    - a "max" block with nothing typed stays empty, and its empty slot no longer says "rounds + reps"
    - `ExerciseLogInput` gets an optional `maxEffortUnit`, so older saved results decode as before
    - tests in SharedModels: the scan mapper keeps the unit, it resolves from the stored value or the movement, a plan saved without it decodes, and the editor draft, a shared copy and the catalog repair carry it; the entry field and the history type follow it
    - not done: tests for the exercise editor reducer, the result form's one-total mode and `freshResults`; they need the app test target
    - not done: the saved score is still a reps total, so the team board shows "267 reps", its block kind stays rounds, and a build from before this change ranks the same block by rounds; a calorie-aware score would need a new `WodScoreResult` case that older builds cannot read
    - not done: built and tried on a device; the new texts are translated in IOS-00230, except the format key "%lld cal"
    - not done: an exercise that was already flagged "max" and also holds a target or a set scheme (older scans) shows "Max effort" on with no value row; switching Target off and on clears it

### IOS-00223 The simulator suites run for a release and on demand, so a develop pull request is checked in about two minutes
    - branch: `dev/IOS-00223/IOS-00223` (from develop)
    - seen: every pull request into develop waited about 16 minutes for the two simulator suites, and the merge into develop ran them a second time on the same code
    - the simulator suites (`WorkoutMirrorLiveTests` and `AppDatabase`) now run for a pull request or a push on release, and on demand through "Run workflow" in the Actions tab
    - a pull request or a push on develop runs only the package suite and the server suite
    - a skipped job shows as skipped; neither branch has required checks, so nothing blocks a merge
    - not done: tried on GitHub; the first pull request into develop should run two jobs, the first into release four
    - not done: the app and AppDatabase tests are only checked when a release is prepared, so run Cmd+U or the on-demand run before a risky change; a break then surfaces with every commit since the last release
    - not done: `context/foundation/infrastructure.md` still lists the trigger as push and pull request on develop and release
    - not done: a single simulator run is still about 16 minutes (packages, a full compile, the simulator start) and has no cache

### IOS-00224 Plan scans can be saved in a release build and sent apart from the diagnostics
    - branch: `dev/IOS-00224/IOS-00224` (from develop)
    - seen: a scan was dumped only in a debug build, so a bad parse on the release install left nothing to look at
    - Developer settings gets a "Plan scans" section with its own switch, off by default in release and always on in debug, and a "Send plan scans" button of its own
    - a saved scan holds the downscaled board photo, the OCR transcript when the backend uses one, the board the model returned and a metadata file
    - the newest 3 scans are kept, with no age limit, so a scan cannot expire before it is sent
    - the scans live in Application Support, outside Files.app and the iCloud backup, like the workout logs; the folders a debug build wrote into Documents are left alone
    - "Send plan scans" zips only the scans and goes through the same composer and share sheet as the diagnostics; the button is off while no scan is saved
    - switching the switch off deletes every saved scan
    - the verbose logs switch moves into a section of its own, so each switch has its text right under it instead of both texts stacking below the second one
    - the verbose logs switch and its text get a Polish translation; they had none
    - not done: built and tried on a device; the scans switch and the send button have not been tried, and nothing has been saved to send yet
    - not done: no tests for the store, the pruning or the bundle
    - done in IOS-00230: the new texts are translated into all five languages
    - not done: both bundles share the subject and the file name pattern of the diagnostics mail, so a scans bundle is told apart only by its content

### IOS-00225 Workout logs can be deleted from Developer settings without switching recording off
    - branch: `dev/IOS-00225/IOS-00225` (from develop)
    - seen: the only way to empty the logs was to switch recording off, which stopped the recording too
    - Developer settings gets a "Delete workout logs" button in a section of its own, with its text right under it
    - it deletes every workout log on this iPhone, the Watch's delivered ones included, and the temporary diagnostics archives; recording and the verbose switch stay as they are
    - it deletes without asking, as switching recording off does; it is off while no log exists or a bundle is being built
    - the count is read when the screen appears and again after a delete, and switching recording off sets it to zero
    - not done: built and tried on a device
    - not done: logs still waiting on the Watch to be transferred are not deleted; that needs a new message to the Watch
    - not done: a delete during a workout lets the next line recreate the file without its header
    - done in IOS-00230: the new texts are translated into all five languages
    - not done: verbose logs have no size limit; a measured log grows about 0.2 MB per hour

### IOS-00226 Two packages nothing imports leave the project: Textual and LNPopupUI
    - branch: `dev/IOS-00226/IOS-00226` (from develop)
    - seen: both packages were linked into the app target while no source file imports or uses either, and LNPopupUI was even embedded in the app bundle as a framework
    - both leave `project.pbxproj`: their package references, build files, product dependencies and the embed entry; the Embed Frameworks phase stays, empty
    - the lock file loses five pins (`textual`, `swiftui-math`, `lnpopupui`, `lnpopupcontroller`, `lnswiftuiutils`) and no other pin changes
    - a comment that named Textual now says "any markdown renderer"
    - not done: built; the project file parses and Xcode reads its targets and resolves the packages, but nothing has been compiled
    - not done: Factory and swift-algorithms stay, as the two legacy targets still use them

### IPAD-00100 GymRoom no longer crashes after about 10 580 diagnostic lines
    - branch: `dev/IPAD-00100/IPAD-00100` (from develop)
    - seen: the iPad app crashed twice during classes with "Thread stack size exceeded due to excessive recursion" on the main thread, each time after about 10 580 lines handed to the log file since launch
    - cause: the receiver of host diagnostics was a bare function kept in an `OSAllocatedUnfairLock`; every read wrapped the stored function once more, so calling it went one level deeper per line
    - the receiver is now kept inside `HostDiagnosticsReceiver`, a struct with the function as its one field, so a read hands back the same value
    - `install`, `write` and `trace` keep their signatures; `GymRoomApp` and the host session are unchanged
    - measured on a Mac with a script of the same shape: the old form dies between 86 000 and 88 000 reads in a debug build and between 104 000 and 106 000 in a release build (8 MB stack); the new form passes 200 000 in both
    - the GymRoom scheme builds for an iPad simulator
    - not done: run on the iPad past 10 600 lines (about 40 minutes with four phones and verbose logs on)
    - done in IPAD-00103 and IPAD-00104: a phone with an old token is told to scan again, and a restarted class keeps its token
    - not done: `GymRoomApp` starts one `Task` per log line, so the order of lines in the file is not guaranteed

### IPAD-00101 GymRoom gets Settings, with a switch that stops class logs
    - branch: `dev/IPAD-00101/IPAD-00101` (from develop)
    - the sidebar gets a third section, Settings, after Classes and History
    - it holds one switch, "Collect logs", on until the trainer switches it off; the choice is kept on the iPad
    - off: the log file gets no line and no new file is started, and the lines from the BLE host and the app lifecycle are dropped before a task is started for them
    - a class started with the switch off writes nothing even if the switch is turned on during it; the next class logs again
    - the switch is in debug builds only, as a release build of the iPad app records nothing
    - the GymRoom scheme builds for an iPad simulator
    - not done: run on a device or in the simulator; the switch was not tapped
    - done in IPAD-00102: the default location section shows in a release build
    - done in IPAD-00105: the new texts are translated into all five languages
    - not done: the log line is still built by the BLE host before it is dropped

### IPAD-00102 GymRoom keeps the box's default location, and a new class starts with it
    - branch: `dev/IPAD-00102/IPAD-00102` (from develop)
    - Settings gets a "Default location" section above Diagnostics: one field for an address or a room, with the same live address suggestions as class creation
    - a tapped suggestion keeps its coordinates; an address typed by hand has none, as in class creation
    - the choice is kept on the iPad: the name, and the latitude and longitude when there are any
    - the sheet for a new class opens with that location and its coordinates already filled in; the trainer can still change it for one class
    - editing an existing class is unchanged, and an empty default leaves the field empty as before
    - typing or tapping again cancels the coordinate lookup of an earlier tap, so its result cannot land on the new text
    - leaving Settings stops a running address search and hides its suggestions
    - the GymRoom scheme builds for an iPad simulator
    - not done: run on a device or in the simulator; nothing was typed or tapped
    - not done: class creation itself can still attach the coordinates of an earlier tap to newer text; that was there before
    - not done: the address field logic now exists twice, in class creation and in Settings
    - done in IPAD-00105: the new texts are translated into all five languages

### IPAD-00103 A phone the iPad refuses is told so, and asks for a new scan
    - branch: `dev/IPAD-00103/IPAD-00103` (from develop)
    - seen: after the iPad app restarted, three phones reconnected with the previous class's session token; the host dropped 985 of their writes in five minutes without a word, so the phones looked connected while their athletes were missing on the iPad
    - cause: heart rate goes as a write without response, so the host had no way to answer a write it refused
    - the host now answers a refused token with one byte, `0xFD`, on the heart-rate characteristic, to that phone only
    - the phone turns it into `PeerEvent.sessionRejected`; the join screen stops sending and searching, drops the scanned code and says the class has a new QR code
    - a phone build from before this change ignores the byte and behaves as it did
    - the link going down after a refusal does not restart the search
    - the GymRoom and WorkoutMirrorLive schemes build for simulators
    - not done: run on devices; no phone has been refused by an iPad with this build
    - done in IPAD-00104: a restarted class reuses its token, so the athlete does not scan again
    - not done: effort points earned since the first join carry into the class joined after the new scan
    - not done: a refusal the BLE stack could not queue is sent again only on the phone's next write
    - done in IOS-00229: the refused state is titled "New QR code needed"
    - done in IOS-00229: the new text is translated into all five languages

### IOS-00227 Watch — the iPhone out of range mark sits above the BPM unit
    - branch: `dev/IOS-00227/IOS-00227` (from develop)
    - seen: the system clock covers the top-trailing corner of the Watch screen, so the orange mark was hidden behind it
    - the mark moves from an overlay on the top-trailing corner to an overlay on the BPM unit, keeping its fade and scale
    - a preview shows the heart rate screen with the iPhone out of range

### IOS-00228 The Health access overlay shows only while the permission sheet is unanswered, and its button asks for access
    - branch: `dev/IOS-00228/IOS-00228` (from develop)
    - seen: a phone with no Health data at all was told access is missing, and the "grant access" button on the overlay did nothing
    - `AuthorizationManager` gets `needsAuthorizationRequest()`: true only while HealthKit says the permission sheet has not been answered
    - Training Readiness reports missing access only when all four components are empty and the sheet is still unanswered; an empty phone that already answered is no longer treated as a refusal
    - the overlay button on Training Readiness and on the Health summary card now sends an action; Stats asks for Health access and refreshes
    - not done: built or run; the change was moved here from a working folder as it was
    - not done: reviewed

### IPAD-00104 A class restarted after the iPad app died keeps its QR code, so the phones come back by themselves
    - branch: `dev/IPAD-00104/IPAD-00104` (from develop)
    - seen: after the iPad app restarted, the phones reconnected with the dead class's session token and were refused until their athletes scanned a new code
    - the iPad keeps the token of the class that is running: the class template, the token and the time it was first started, on the iPad
    - starting the same class again less than three hours after its first start, when it was never ended, uses that token; the QR code and the phones' tokens match, so they come back without a scan
    - ending the class from the trainer's confirm dialog forgets the token, so the next class of the same template gets a new one; so does a different template, and a start after three hours
    - the restart still opens a new session record, so history shows two sessions for a class that crashed; the old one has no end time, as after any crash
    - the GymRoom scheme builds for an iPad simulator
    - not done: run on the iPad; no class was crashed and restarted with this build
    - not done: the trainer still has to open the class and tap Start; the iPad does not reopen it by itself
    - not done: the window of three hours is a constant, not a setting

### IPAD-00105 The Settings texts of GymRoom are translated into German, Spanish, French and Italian
    - branch: `dev/IPAD-00105/IPAD-00105` (from develop)
    - seen: the six texts added with Settings and the default location (IPAD-00101, IPAD-00102) had a Polish translation only
    - they now also have German, Spanish, French and Italian, in the tone the catalog already uses: du, tú, vous, tu
    - done: built in the 0.9.7 release builds
    - done in IPAD-00105 and IOS-00230: every GymRoom text in use is translated (the count of eleven was wrong; IOS-00230 translated the last five)

### IOS-00230 The texts still missing in German, Spanish, French and Italian are translated, and three missing Polish ones added
    - branch: `dev/IOS-00230/IOS-00230` (from develop)
    - seen: 194 texts of the iPhone app, 11 of GymRoom and 6 of the Watch had no German, Spanish, French or Italian; about 80 of the iPhone ones are used on screen
    - 108 texts are translated into the four languages in the tone the catalogs already use: du, tú, vous, tu; the units, the heart rate formulas and their descriptions, Bluetooth, plan chat with AI, plan scans and the Watch alerts are among them
    - "max cal", "max m", "max s", "Max effort" and the Watch "%lld %@" also get Polish
    - a native-level read of the result changed five wordings: Stromsparmodus, Suche starten, Ranking nach, the St. James project in Italian and Abandonner for Discard in French
    - not done: seen in the app; only the catalogs changed and the JSON was checked
    - done: the Settings texts in IPAD-00105, the join-sheet texts in IOS-00229
    - not done: `HealthMetricSummaryDetailsCardFeature` is a type name that ended up as a key; left alone
    - not done: about 80 keys marked stale or found only in comments or tests are translated where listed above and otherwise left; format-only keys such as `/%lld` and `%lld cal` have no use in code and stay empty
    - not done: the Polish text of "Per athlete" is still English
    - not done: Spanish "Apple Salud" and French "Apple Santé" follow the Apple names of the Health app and were not checked on a device

### IOS-00229 The join live class sheet shows cards and a details list, and leaving is a quiet button
    - branch: `dev/IOS-00229/IOS-00229` (from develop)
    - seen: the sheet was a centered icon with loose text, a spinner scaled by hand, a nick as small print, no title, no scrolling, and a loud red button to leave in every phase
    - the sheet gets a title, a scrolling body and its buttons pinned at the bottom
    - the start and lost states use the native empty-state view on the app's card; searching uses the native progress view on the same card
    - a details card lists the class (from the scanned code), the nick and, once connected, a green status line that the heart rate is being sent
    - the lost state says "new QR code needed" when the host refused the code, and "connection lost" after the five-minute timeout
    - leaving is a quiet glass button with red text; scanning is the one prominent button
    - the change of phase is animated
    - the actions sent are the same as before; the feature is unchanged
    - eleven new texts, and the text of IPAD-00103, translated into German, Spanish, French, Italian and Polish
    - the WorkoutMirrorLive scheme builds for a simulator
    - not done: seen on a simulator or a phone; the previews were not opened
    - not done: the layout in the medium sheet on a small iPhone is unchecked; the body scrolls if it does not fit
    - done in a release fix: the details section always shows the nick

### IOS-00232 The scan names a movement from the catalog and keeps how it is done in the notes
    - branch: `dev/IOS-00232/IOS-00232` (from develop)
    - seen: the unrecognized-exercise list kept filling with plain variants ("strict pull-ups", "box sled push", "alternating kettlebell snatch"), and each alias meant an app release; the scan prompt itself taught "alternating dumbbell snatch", a name the catalog cannot match
    - the scan prompt says the movement name is a catalog movement: a word that only says how it is done (strict, shuttle, alternating, tempo, paused, negatives) leaves `name`, stays in `rawName` and is said once in the section's notes; a word that makes another movement (push press, reverse lunges, sumo deadlift) stays
    - the prompt carries the 132 movement names of the app's catalog, written by `scripts/sync-catalog-names.js` from `ExerciseType.swift`; a test fails when the list and the catalog differ
    - the worked example no longer names a movement "alternating …"
    - only the server changes: the app needs no release and an old app ignores nothing it did not already read
    - deployed to production with `firebase deploy --only functions:scanBoard,functions:refinePlan` (the export names have capitals)
    - a try on one real board (12:39) gave only catalog names, with the negatives of the HSPU in the notes, but the notes held a word the board does not carry and the Rx+ and Pro loads stayed in the notes; so the notes now name every qualifier left out of a name in the board's words (a Z-press is a shoulder press with the note "Z-press, seated."), and loads written below the list with a label ("KB: +20/28 kg; PRO: 32/24 kg") become further tiers of that movement
    - not done: the second round of rules was not tried on a board
    - not done: the plan chat (`refineplan`) embeds the same rules and so changes with it; its answers were not tried
    - done: the plan card shows the plan's notes (`WorkoutBlockContent`); not traced from a scan end to end
    - not done: the movements the catalog lacks (Z-press, Arnold press, shuttle run as its own movement) are still unknown to the app

### IOS-00233 The result screen is checked scenario by scenario, and each decision is pinned by a test
    - branch: `dev/IOS-00233/IOS-00233` (from develop)
    - seen: the Summary result cards were never checked against every kind of block (strength, rounds, EMOM, Tabata, For Time with and without a cap, ladders, fitness run, AMRAP, mobility, intervals); several showed the wrong label, a field the plan could not fill, or no way to enter what happened
    - `PLANS/wyniki-treningu-scenariusze.md` lists scenarios S1–S20, each with the board, what the card does, what was decided and the preview that shows it; every scenario has a `#Preview` named "S<n> · …" and a `/// Scenario <n>` doc comment
    - a block of rounds without weights is named "N rounds" and asks for "Enter results"; olympic weightlifting is named "Weightlifting"; an unfinished For Time without a cap says "No cap" (translated in de/es/fr/it/pl)
    - an EMOM's reps and set schemes are multiplied by its rounds; a block scored by totals is prefilled only where the plan counts the movement itself (reps, calories, metres), never for "max" or timed work
    - a set can count metres (`SetEntry.meters`), a ladder with two movements scores a stop inside a round (`LadderScore`), and a fitness run, an open ladder and a rounds-plus-reps entry follow the decisions in the plan
    - the card labels (`chipTitle`, `roundsBlockCount`, `emptyActionTitle`, `capScoreText`) moved from the view to `WODScoringFeature+Labels.swift` so they can be tested
    - the scan prompt was fixed for a bar complex and for loads written under the list (deployed to the dev backend only)
    - tests are named by scenario ("S7 · …"): `ResultScenariosTests`, `WODScoringFeatureTests`, `LadderScoreTests`, `ExerciseLogInputSetColumnsTests`; a test fails when a decision changes, and a decision changes only after a conversation, then plan, test and preview together
    - seen on a simulator: the previews S4–S20 were opened and checked; the app tests (12 scenario tests, 29 card tests) and the SharedModels package (350 tests) pass
    - done: the scan prompt fix is deployed to production; the prompt lives on the server, so the release app uses it too
    - not done: Tabata best-round scoring and time worked for a For Time without a cap are separate tickets; the bar complex was done in IOS-00234 and the percent-of-max load in IOS-00238
    - not done: history views were not checked for `SetEntry.meters`

### IOS-00234 A bar complex is one exercise that carries its movements, from the scan to the result
    - branch: `dev/IOS-00234/IOS-00234` (from develop)
    - scan server: SU reads as single unders, never sit-ups
    - shared models: an exercise can be a bar complex that carries its movements
    - plan editor: pick Bar complex, add its movements, keep them with the exercise; Duplicate in an exercise's menu copies it right below, parts included
    - scan: a bar complex the board spells out becomes one exercise with its movements, and the review does not report it as missing from the catalog
    - result card and entry: a bar complex is one row, entered once, stored per movement, so each movement counts in statistics
    - catalog: landmine press and landmine row are known movements
    - scan prompt: every line of the board's list is one movement; repeats are never merged
    - later: renamed to "Complex" in IOS-00244

### IOS-00235 A class can be joined with a four-digit code, also from a workout started on the Watch
    - branch: `dev/IOS-00235/IOS-00235` (from develop)
    - join code: a class is joined with four digits; PeerMirror builds for watchOS
    - Gym Room shows the class code under the QR
    - the iPhone sends the nick, the device id and the max heart rate to the Watch
    - Watch: a workout starts on the Watch and joins a class by code

### IOS-00236 Readiness scores each signal against the user's own variation over 28 days
    - branch: `dev/IOS-00236/IOS-00236` (from develop)
    - resting heart rate, HRV and sleep move on a continuous ramp counted in the user's own standard deviations, instead of fixed steps in bpm, ms and hours
    - every baseline draws 28 days with data from the 49-day pool
    - algorithm version 6, so history is rebuilt; Debug builds log each component's breakdown
    - the explanation screen, the Watch details row and the AI prompt describe the new baseline and scoring, in all five languages

### IOS-00237 Plan history opens the activity itself and shows the change since the last time
    - branch: `dev/IOS-00237/IOS-00237` (from develop)
    - seen: from Plan → History → a day's results, the "Activity" toolbar button presented Activity Details as a full-screen cover inside a new navigation stack; the screen had no close control and a cover cannot be swiped away, so it could not be left
    - a history row now fetches the linked `HKWorkout` and pushes Activity Details onto the stack, so the back arrow returns to the history; the row shows a spinner in place of its chevron while the workout is fetched
    - when the workout is gone from HealthKit, or the fetch fails, the stored results screen (`WorkoutPlanScoreDetailFeature`) opens instead; that screen lost its "Activity" button and its cover and now only displays the score
    - beside every WOD result a badge gives the difference to the same-named result of the nearest older execution (`WodScoreChange` in SharedModels): time, load, reps, AMRAP rounds or reps, and remaining reps under the same cap; green when it improved, gray when it did not, no badge when equal or not comparable
    - an "Effort" row under the results shows the execution's effort points and their signed change against the nearest older execution that has points; nothing is shown for a workout without points
    - differences are computed once per load in the reducer, and effort points come from the local store only; a reload cancels the fetch still in flight (`WorkoutPlanScoreListCancelID`)
    - no new strings: "Effort" and "%lld pts" already existed in every language
    - seen: the SharedModels package builds; the change was reviewed by reading the code
    - not done: nothing was checked in the running app by the author of the change
    - not done: going from a capped result to a finished one (`timeCap` → `forTime`) shows no badge, although it is the clearest improvement
    - not done: two WODs with the same name in one plan are both compared with the same older result
    - not done: effort points are read with one query per history row; a single batched query in `EffortScoreClient` would be cheaper
    - not done: the Pro lock that Activity applies to older workouts is not applied on this path, as it was not before
    - decided: the WOD description text is not added to Activity Details; the card's list of movements carries it

### IOS-00238 The plan card in a live workout shows the block as rows and converts percentages to kilograms
    - branch: `dev/IOS-00238/IOS-00238` (from develop)
    - seen: during a live workout the plan card printed the block as one paragraph of text, while the plan detail showed the same block as a badge, a format row and one row per movement
    - the block's rows moved out of `WorkoutDetailContent` into a shared view, `WorkoutBlockContent` (`WorkoutMirrorLive/UI/WorkoutBlockContent/`), and the live plan card (`PhasePanelView`) now renders the current block with it; warm-up and cool-down still show their notes
    - a set row is a grid: label, count and load in separate columns, the load in blue ("3×" + "70%", "3×" + "60 kg"); the "@" connector is gone on every screen that uses the shared view
    - a movement that prescribes a percent of the max, in its sets or in a load tier, shows a "Convert to kg" text button under its rows in the live workout only (`onConvertTapped`; the other screens pass nothing)
    - the button opens a sheet (`PercentLadderFeature`) with one row per prescription: set, count, percent, kilograms; the kilograms are the percent of a base weight, rounded to 2.5 kg
    - the base starts at the best PR Board entry for the movement and a stepper moves it in 2.5 kg steps; after a move the sheet names the record and offers "Back to record"; a movement without a record shows no kilograms until the first step, which lands on 20 kg
    - "Apply" puts the kilograms on the plan card beside the percentages for the rest of the workout (`PhasePanelFeature.State.appliedLadders`, by exercise id); the button then reads "From your record of …" or "Counted from …", and the sheet offers "Remove from the plan card"; the saved plan and the PR Board are not changed
    - "Apply" is enabled only when it would change the card, and it skips a movement whose base was never set; any movement can be converted, also one the PR catalog does not know
    - the arithmetic is a pure function in SharedModels (`PercentLadderBuilder`, models `PercentLadder` and `PercentLadderRow`); the app reaches it through `PercentLadderClient`, which reads the entries with `PREntryClient`
    - the exercise-to-PR-movement bridge moved from a private helper in `PRSuggestionBuilder` to `PRCatalog.weightMovement(for:)`; behaviour is unchanged
    - new strings in de, es, fr, it and pl: "Convert to kg", "From your record of %@ kg", "Counted from %@ kg", "Conversion to kg", "Count from", "Your record", "Your record: %@ kg", "from %@", "Back to record", "No record. Set the weight you take as 100%.", "Remove from the plan card", "Kilograms are the plan's percent of the weight above, rounded to 2.5 kg."
    - seen: a scanned board with a two-wave snatch, a 5-4-3-2-1 back squat and an EMOM of power cleans at 70% kept every percentage; the sets carried them for the first two and a load tier for the third
    - seen: the SharedModels package builds and its 353 tests pass; the plan card and the first version of the sheet were run on a phone
    - not done: the stepper, "Back to record", "Apply" and "Remove from the plan card" were reviewed by reading the code and not run in the app by the author of the change
    - not done: no tests for `PercentLadderBuilder` or the two features
    - not done: the exercise editor cannot enter a percent by hand; a percent reaches a plan only through a scan
    - not done: a movement without a record gets no starting value from the workout history; the athlete sets the base by hand
    - not done: the base cannot be typed or picked from a wheel, and the stepper does not snap a record such as 76 kg to the 2.5 kg grid
    - not done: applied kilograms do not prefill the weight fields of the summary, and they are lost when the app is killed mid-workout
    - not done: the sheet is attached to the plan card, which exists only in portrait; rotating with the sheet open was not checked
    - not done: a load tier with different percentages for men and women gives two unlabelled values
    - not done: rounding is fixed at 2.5 kg and the unit at kilograms
    - not done: the timer still re-evaluates the whole plan card every second
    - decided: no weight is suggested on its own; the app converts only the percentages the plan gives, and only when asked
    - decided: the record counts as 100% and the best entry overall is used

### IOS-00239 The plan editor shows a Rounds block's exercises
    - branch: `dev/IOS-00239/IOS-00239` (from develop)
    - seen: opening a Rounds block in "Edit Workout" showed only the timer; the block's exercises and the add button were hidden, so a scanned "3 min on / 1 min off" WOD could not be edited
    - cause: the editor treated Rounds as a bare timer with no exercises (IOS-00129), while the scan maps an on/off board with movements to Rounds and keeps the movements (IOS-00157-B1)
    - `WorkoutSessionEditorView` now shows the exercises card for every type when the block has exercises, and the add button for every type; the card fades in and out
    - saving a Rounds block still needs only the interval, so a bare boxing timer saves as before
    - checked on the simulator: a scanned Rounds block shows its exercises and the add button, and Clean and Jerk could be opened, switched from barbell to dumbbell and saved
    - a plan weight holds half kilograms: `WeightConfiguration.men` / `women` are `Double?` instead of `Int?`, and the scan keeps a board's 22.5 kg instead of rounding it to 23 (known issues M-A7 and M-A8 in `ScannedBoardMapperLoadsTests` are fixed and unwrapped)
    - choosing a dumbbell in the exercise editor turns the untouched 60/40 kg default into 22.5/15 kg, and the Weight switch starts there; a load the user set stays; the weight stepper moves 0.5 kg for a dumbbell and 1 kg otherwise
    - weights show the half kilo in the user's locale ("22,5 kg"); the plan snapshot writes "22.5/15kg"
    - decided: no compatibility with older app versions, since the app is not released yet
    - not done: the live session was not checked for how it shows a Rounds block's exercises
    - checked on the simulator: barbell 60/40 became 22.5/15 on choosing a dumbbell, the steppers moved 22.5 → 23 and 15 → 14.5, a typed 23/14.5 stayed when switching to a barbell, and the plan card showed "M: 22,5 kg / W: 14,5 kg"

### IOS-00240 The scan reads the ADVANCE board's blocks, names and loads right
    - branch: `dev/IOS-00240/IOS-00240` (from develop)
    - seen: scanning the handwritten "ADVANCE" board (A 5× every 2:30, B / B1 EMOM 6, B2 AMRAP 4 2-4-6-8…) gave blocks named "Thrusters" and "WOD 1-3" instead of A, B, B1, B2, no loads in the B2 AMRAP, C2B "+15-30 kg" read as women 30 / men 15, the second "rest 2'" lost and the first put on power snatch as rest between sets, the "++" minimum load and the green warm-up column dropped, and the finding "the reader was not sure about: loads" with the field name untranslated
    - `ScannedBoardAdvanceBoardTests` holds the reader's reply for this board verbatim and checks what maps right today: four blocks, B and B1 EMOM reps, rep ranges and Rx / Rx+ loads, the B2 open ladder
    - known issue in that suite: block names lose the board's marker (the reader sent A., B., B1., B2. as `label`; the mapper prefers `name`)
    - a lift without a load in a later block takes the kg load of the same lift with the same equipment written in an earlier block (weight and every tier), and its info says "Load as in <block>"; a lift with its own load or written sets keeps what it has, a percent load does not carry, bodyweight movements are untouched — B2's power snatch now gets Rx 50/30 + Rx+ 60/45 and its power clean 60/35
    - the review card names the fields loads, sets, targetValue and restBetweenRoundsSec in the athlete's language ("Odczyt nie był pewny: ciężary.") instead of the raw schema key, in de/es/fr/it/pl
    - the reader prompt keeps a load added to a movement done without equipment ("@ +15-30 kg", "weighted", a vest) out of the load fields and in the notes, a range there being one choice for all and a vest pair men / women; notes are written in the athlete's language even on an English board; six passages the prompt said twice were cut to stay under the 24 KB budget (24 252 B) — on dev the C2B pair was gone in 4 of 6 scans, never before
    - not done: a second load written under the first inside a set scheme (thrusters 60 / 30 kg — a prompt rule for it did not take, 0 of 2 scans), "++" as "or heavier" (its prompt rule cost the thrusters' women's load, withdrawn), the side warm-up column; rest after a block and block names wait for a decision

### IOS-00241 Watch — the workout type picker can be left with Back
    - branch: `dev/IOS-00241/IOS-00241` (from develop)
    - seen: after "Start workout" on the Watch the workout type picker had no back button or gesture; the only way out was a Cancel below all eight types
    - cause: the picker was a plain overlay, not a navigation push, so watchOS gave it no system back
    - the idle `TabView` sits in a `NavigationStack` and the picker is pushed with `navigationDestination(item:)`; the system back chevron and the edge swipe pop it
    - the bottom Cancel, `cancelTapped` and the `dismiss` dependency are gone; the last type gets the same empty space below as the first above
    - the Start workout button shows `play.fill` instead of `figure.run` (which looked like Running) and bounces once when its tab comes up
    - `ReadinessView` drops its own `NavigationStack`, so the readiness breakdown pushes onto the same root stack instead of a nested one
    - not done: not built or checked on the Watch yet

### IOS-00242 Scan — counts written per line stay on their lines instead of a ladder
    - branch: `dev/IOS-00242/IOS-00242` (from develop)
    - seen: a board listing "21 hang squat clean, 21 pull-ups, 15 hang squat clean, 15 C2B, 9 …, 9 …" came back as a 21-21-15-15-9-9 ladder over every movement, so the result asked for 90 reps of each
    - `withLineCountsOutOfLadder` in both chains (scan and chat) gives each line its own count back and drops the ladder, for the two shapes the reader returned: counts folded into the ladder, or the ladder copied next to the counts; a real ladder (Fran, alternating movements, rounds, open ladders) stays
    - the reader prompt says a count before a line naming its own movement is that line's count, and every such line stays its own movement even when its name repeats
    - the scan prompt budget is 28 KB instead of 24 KB
    - checked on dev: the board scanned as six lines, one round, 21/21/15/15/9/9

### IOS-00243 Catalog — Hang Squat Clean and Hang Squat Snatch
    - branch: `dev/IOS-00243/IOS-00243` (from develop)
    - seen: boards write "hang squat clean" and "hang squat snatch", but the catalog had only "Hang Clean" and the power variants
    - `hangClean` is shown as "Hang Squat Clean"; a new `hangSquatSnatch` (Olympic lifting, barbell) with aliases "hang squat snatch", "hang snatch", "hang full snatch", "HSS"
    - `catalogVersion` 13, so saved plans re-match their names; the reader prompt's catalog names were synced by `scripts/sync-catalog-names.js`

### IOS-00244 Scan — a complex is "Complex", with a barbell, dumbbells or bodyweight
    - branch: `dev/IOS-00244/IOS-00244` (from develop)
    - seen: a complex done with push-ups and dumbbells was still named "Bar complex"
    - the complex row, the result card, the result editor and the exercise editor toggle say "Complex" ("Kompleks" in Polish), in de/es/fr/it/pl
    - the reader prompt and the schema read a named complex of barbell, dumbbell, kettlebell or bodyweight movements as one movement named "complex"
    - not done: plans saved before keep the name "Bar complex"

### IOS-00245 Scan — "build to 1RM" asks for the load, not max reps
    - branch: `dev/IOS-00245/IOS-00245` (from develop)
    - seen: "Clean and Jerk — build to 1-rep max" came back as one set marked max, so the plan showed "Seria 1 … max" and the result asked for reps instead of kilograms
    - `withHeavySingleAsLoad` in both chains turns one max set with no load into a plain set of one rep, when its value is 1 or the block note names a 1-rep max ("1-rep max", "1RM", "heavy single"); "3x max" and a heavy single before written sets stay as they are
    - the reader prompt says a lone "build to 1RM" is one set of one rep, never maxEffort
    - checked on dev: the board's Clean and Jerk scanned as one set of 1 with the note "Build to 1-rep max"

### IOS-00246 Result — sets can be added and removed while entering a result
    - branch: `dev/IOS-00246/IOS-00246` (from develop)
    - seen: "build to 1-rep max" gave one set row, so the climbing sets (70, 80, 90 … 110 kg) and their volume could not be logged
    - the set table offers "Add set" and "Remove last set" while editing; a new set repeats the last count with an empty load, the first set always stays, rows and buttons animate in and out
    - added sets are saved with the result and count in volume, the heaviest set and PRs; a read-only card shows no buttons
    - preview "Edycja — Clean and Jerk, build to 1RM (dodaj serię)" in `InlineResultEditor.swift`
    - not done: checked only in the preview's design and a simulator build; the result screen needs a finished workout with a heart-rate sensor

### IOS-00247 Team — effort points from heart rate are shared only with the health data consent
    - branch: `dev/IOS-00247/IOS-00247` (from develop)
    - seen: a Team group entry always carried `effortPoints` from heart rate, while only `kcal` waited for "Share kcal" (off by default); effort points are health data too
    - one toggle, "Share kcal and effort points" (`shareHealthData`, still stored as `teamShareKcal`, off by default), covers kcal and every heart-rate field of the entry
    - with the toggle off the Summary builds the entry from no heart rate: no `effortPoints` or `weightsVersion`, `hrVerified` and `startedAfterActivity` false, `measuredMinutes` 0; `TeamEntryBuilder` is unchanged
    - with the toggle off the Summary does not ask HealthKit for the max heart rate when saving
    - editing an entry with the toggle off removes its earlier effort points, since the entry is written whole (`setData` without merge)
    - the toggle's hint says where the data comes from (heart rate and energy in Health), who sees it (members of this group), that effort points place the member in the effort ranking, that without consent only the result is sent, and that it can be changed with every workout; "Effort counts the first … minutes" shows only while the toggle is on, and fades in and out
    - the leaderboard shows "measured …/… min" only on an entry that has effort points
    - new strings in de, es, fr, it and pl; the two replaced keys are removed
    - decided: a member who keeps the toggle off has no place on the effort ranking and adds no points to the week, while the workout still counts
    - not done: not built or run; the plan editor still says "Effort points rank everyone either way"

### IOS-00248 Publishing a plan no longer says effort points rank everyone
    - branch: `dev/IOS-00248/IOS-00248` (from develop)
    - seen: the footer under the scored blocks said "Effort points rank everyone either way", but since IOS-00247 a member without the health data consent sends no effort points and has no place in the effort ranking
    - the footer says effort points rank everyone who shares them, in de, es, fr, it and pl
    - not done: not built or run

### IOS-00258 Stats — a Night vitals card with breathing, blood oxygen and wrist temperature
    - branch: `dev/IOS-00258/IOS-00258` (from develop)
    - seen: Today shows resting heart rate, HRV, sleep and activity, but not the other measurements the watch takes during sleep
    - a display-only card below the four tiles shows last night's respiratory rate, blood oxygen and wrist temperature, each against the owner's own typical range: mean ± 1 SD of up to 28 earlier nights from a pool of 49, at least 7 nights needed
    - status colours: green within the range, mint above, orange below, grey when there is nothing to judge; it is statistics of the owner's nights, not a medical assessment, and it has no effect on the readiness score
    - blood oxygen's typical zone runs up to 100 %, so a higher value is never flagged
    - the title opens a detail screen per vital sign: value, range bar with a numeric axis, the last 14 nights on a chart that can be dragged to pick a night; the background is washed in today's readiness colour
    - the card takes no room until it has data; before Health has been asked it shows the shared "Health access required" overlay; it is locked behind Pro like the tiles above it, and hidden from VoiceOver while locked
    - readings come only from Apple Health sources (`AppleHealthSources`); `NightVitalsReader` and `NightVitalSampleIndex` in HealthHub, the models in SharedModels
    - a read stays fresh for 30 minutes on the same day, so health updates do not reread 50 days; an open detail screen keeps the card until it is closed
    - a failed query shows that vital as not recorded; only when all three fail does the card keep what it shows
    - `OverlayView.unauthorized(message:)` takes an optional message
    - new strings in de, es, fr, it and pl
    - decided: the typical range is mean ± 1 SD inferred from another app, not a published formula
    - not done: `NSHealthShareUsageDescription` does not mention breathing, oxygen and temperature; labels in the detail chart are not translated

### IOS-00259 Workout setup — one screen instead of the three-step wizard
    - branch: `dev/IOS-00259/IOS-00259` (from develop)
    - seen: starting a workout took three steps (heart-rate source, activity, start) and asked for the same choices every time
    - storage keys: the last picked activity and heart-rate source are stored as `lastWorkoutType` and `lastHeartRateDevice`; `DeviceOption` gains a `storageKey`, and `mirror` is never restored
    - the Bluetooth devices screen is pushed inside the setup sheet instead of opening a second sheet; leaving it stops the scan; status monitoring starts once per presentation
    - `ConfigurationView` is one sheet in the app's glass style: `ActivityWheel` keeps the picked activity centred, `HeartRateSourceTile` shows each heart-rate source, the round pink `StartWorkoutButton` stays pinned at the bottom; the full-height sheet enlarges the wheel and spreads the content; it opens with the last choice, or with Cross the first time
    - tapping the watch or the belt checks it again and marks its tile with a checkmark or an exclamation mark (`HeartRateStatusBadge`); a source that is not ready, AirPods and other sensors also show a one-line hint; the broadcasting alert stays for other sensors, the AirPods one is gone; the sensor search is a toolbar button shown only for the belt and other devices
    - a plan start shows its activity as fixed and does not replace the remembered one
    - cleanup: `DeviceFeature`, `ActivityPickerFeature`, `SetupPhase`, the unused `CancelID`, the `quickPickerWorkouts` key and four strings are removed
    - new strings in de, es, fr, it and pl
    - decided: a source is checked when it is tapped, and Start stays available when the watch or the belt is not ready
    - checked in the simulator: the wheel, the sensor button, both sheet heights, dark mode, the largest text, the exclamation mark, the one-line hints, the broadcasting alert (Cancel and OK) and a start from a personal plan
    - not done: not checked with a real belt, a paired watch or a start from a team plan

### IOS-00260 Stats — the Night vitals card shimmers while it loads
    - branch: `dev/IOS-00260/IOS-00260` (from develop)
    - seen: the card took no room until its first answer and then popped in, and a pull to refresh never made it shimmer like the other cards
    - the card shows a skeleton until its first answer, and over its readings while a pull to refresh runs; the shimmer lasts at least 0.5 s, alongside the read
    - a pull to refresh always reads again; health updates in the background keep the 30-minute limit and do not shimmer (`refreshIfStale`)
    - when a query fails and no other has a value, the card keeps what it shows instead of hiding
    - a pull that SwiftUI cancels no longer cancels the reads, which could leave a card shimmering
    - decided: the card still hides when Health has nothing for the night
    - not done: without readings on the card the 30-minute limit does not apply, so every health update reads again

### IOS-00261 Activity details — unlink a plan from a workout
    - branch: `dev/IOS-00261/IOS-00261` (from develop)
    - seen: a plan linked to an activity could not be removed or swapped; "Add plan" disappeared after linking and nothing took its place
    - a toolbar menu shows "Unlink plan" while a plan is linked; it asks first, then removes the link, the results and the exercise logs of that workout in one database write (`WorkoutPlanScoreClient.unlink`)
    - the "Add plan" icon is there from the start, greyed out until the database answers; a refetch keeps the results on screen
    - "Add plan" comes back right after, so swapping a plan is unlink, then add
    - the plan icons are a pair: `text.badge.plus` to link, `text.badge.minus` to unlink
    - new strings in de, es, fr, it and pl
    - decided: unlinking is allowed after the edit window too; the workout, the plan, PR board entries and the Team leaderboard entry stay
    - checked in the simulator: linking, cancelling, unlinking and linking the same plan again, with the database rows counted after each step
    - not done: the greyed-out icon was type-checked but not run; the error alert and a workout saved from a real watch were not checked

### IOS-00262 Plan chat — the conversation is kept until the plan is saved
    - branch: `dev/IOS-00262/IOS-00262` (from develop)
    - seen: closing the AI chat to look at the plan dropped the conversation, so the next correction started from nothing
    - the plan preview keeps the chat when its sheet closes with the button, by swiping or with "Apply"; opening it again brings back the messages, the typed text and a correction not applied yet
    - after "Apply" the chat goes on from the corrected plan
    - closing while the AI is writing drops the reply and puts the message back in the field
    - "New chat" in the chat's toolbar starts over from the current plan; before, closing the chat was what reset the limit of six messages
    - the chat's "Cancel" is now "Close", as nothing is lost, and the limit text mentions a new chat
    - new and changed strings in de, es, fr, it and pl
    - decided: the chat lives in memory only and goes away with the plan preview
    - not done: type-checked, not built or run
