/-!
Lean-facing semantic axes extracted from the Baseline A differential study.

This is intentionally a small interface model, not a complete Verilog
semantics. It records choices that otherwise get silently baked into a Lean
formalization: value domain, initial state, out-of-range indexing, division by
zero, delays, initial-block nonblocking assignment, conflicting drivers,
unsized literal extension, and arithmetic operand context.
-/

namespace VerilogSemantics

inductive LogicVal where
  | zero
  | one
  | x
  | z
deriving Repr, DecidableEq

structure Word where
  width : Nat
  bits : List LogicVal
deriving Repr, DecidableEq

namespace Word

def zero (width : Nat) : Word :=
  { width, bits := List.replicate width .zero }

def one (width : Nat) : Word :=
  { width, bits := List.replicate width .one }

def unknown (width : Nat) : Word :=
  { width, bits := List.replicate width .x }

def highZ (width : Nat) : Word :=
  { width, bits := List.replicate width .z }

/-- Bit zero is the first list element. -/
def bitAt (word : Word) (index : Nat) : LogicVal :=
  word.bits.getD index .x

end Word

inductive ValueDomain where
  | fourState
  | twoStateZero
deriving Repr, DecidableEq

inductive InitialValue where
  | zero
  | unknown
deriving Repr, DecidableEq

inductive DelayBehavior where
  | timed
  | ignored
deriving Repr, DecidableEq

inductive OutOfRangeBehavior where
  | unknown
  | modulo
deriving Repr, DecidableEq

inductive DivisionByZeroBehavior where
  | unknown
  | zero
deriving Repr, DecidableEq

inductive InitialNbaBehavior where
  | deferred
  | immediate
deriving Repr, DecidableEq

inductive ConflictBehavior where
  | fourStateResolve
  | firstDriver
  | lastDriver
deriving Repr, DecidableEq

inductive UnsizedBasedExtension where
  | zero
  | sign
deriving Repr, DecidableEq

/-- How assignment context influences the base operand of `**`. -/
inductive PowerBaseContext where
  | selfThenExtend
  | widenBeforePower
deriving Repr, DecidableEq

/-- Resolution of enabled 0 and 1 tri-state drivers. -/
inductive TriStateConflictBehavior where
  | fourStateResolve
  | booleanOr
  | firstDriver
deriving Repr, DecidableEq

/-- Observed winner policy for separate processes scheduling the same NBA target. -/
inductive CrossProcessNbaBehavior where
  | firstScheduled
  | lastScheduled
  | firstDriverConstant
deriving Repr, DecidableEq

inductive CallableLocalLifetime where
  | staticPersistent
  | reinitializedPerCall
deriving Repr, DecidableEq

inductive CallableRecursionSupport where
  | supported
  | unsupported
  | frontendCrash
deriving Repr, DecidableEq

inductive ActualArgumentOrder where
  | leftToRight
  | rightToLeft
deriving Repr, DecidableEq

/-- Copy-back behavior for a task output assigned with a nonblocking assignment. -/
inductive TaskNbaOutputBehavior where
  | copyBeforeUpdate
  | immediateUpdate
deriving Repr, DecidableEq

inductive ImplicitNetPolicy where
  | allowScalar
  | reject
  | allowEvenWhenDisabled
deriving Repr, DecidableEq

inductive UndeclaredProceduralPolicy where
  | reject
  | inferScalarNet
deriving Repr, DecidableEq

inductive TimedForeverBehavior where
  | togglesWithTime
  | delayErasedInLint
  | acceptedUnconnectedOutput
deriving Repr, DecidableEq

inductive SynthesisDirectiveHandling where
  | ignored
  | assertionChecked
  | synthesisAttribute
deriving Repr, DecidableEq

inductive TranslateOffHandling where
  | ignored
  | removedForSynthesis
deriving Repr, DecidableEq

inductive BlackboxHandling where
  | executeBody
  | blackbox
deriving Repr, DecidableEq

/--
A tool profile makes semantic choices explicit. `none` means that this study
did not establish a native runtime interpretation for that axis.
-/
structure ToolProfile where
  valueDomain : ValueDomain
  initialValue : Option InitialValue
  delays : DelayBehavior
  outOfRange : Option OutOfRangeBehavior
  divisionByZero : Option DivisionByZeroBehavior
  initialNba : Option InitialNbaBehavior
  conflicts : Option ConflictBehavior
  unsizedBasedExtension : Option UnsizedBasedExtension
  powerBaseContext : Option PowerBaseContext
  triStateConflicts : Option TriStateConflictBehavior
  crossProcessNba : Option CrossProcessNbaBehavior
  callableLocals : Option CallableLocalLifetime
  callableRecursion : Option CallableRecursionSupport
  actualArgumentOrder : Option ActualArgumentOrder
  taskNbaOutput : Option TaskNbaOutputBehavior
  allowsZeroArgumentFunctions : Bool
  implicitNetPolicy : ImplicitNetPolicy
  undeclaredProcedural : UndeclaredProceduralPolicy
  allowsDuplicateWireDeclarations : Bool
  allowsConflictingWireRegDeclarations : Bool
  allowsLateNonAnsiPortDeclarations : Bool
  supportsDynamicLoopBounds : Bool
  supportsWhileInAlways : Bool
  supportsNamedDisableLoopExit : Bool
  supportsBreakContinue : Bool
  supportsDoWhile : Bool
  timedForever : Option TimedForeverBehavior
  fullCaseDirective : SynthesisDirectiveHandling
  parallelCaseDirective : SynthesisDirectiveHandling
  translateOff : TranslateOffHandling
  blackboxAttribute : BlackboxHandling
  supportsSimulation : Bool
deriving Repr, DecidableEq

def icarusVerilog11 : ToolProfile where
  valueDomain := .fourState
  initialValue := some .unknown
  delays := .timed
  outOfRange := some .unknown
  divisionByZero := some .unknown
  initialNba := some .deferred
  conflicts := some .fourStateResolve
  unsizedBasedExtension := some .zero
  powerBaseContext := some .selfThenExtend
  triStateConflicts := some .fourStateResolve
  crossProcessNba := some .firstScheduled
  callableLocals := some .staticPersistent
  callableRecursion := some .supported
  actualArgumentOrder := some .leftToRight
  taskNbaOutput := some .copyBeforeUpdate
  allowsZeroArgumentFunctions := false
  implicitNetPolicy := .allowScalar
  undeclaredProcedural := .reject
  allowsDuplicateWireDeclarations := false
  allowsConflictingWireRegDeclarations := false
  allowsLateNonAnsiPortDeclarations := false
  supportsDynamicLoopBounds := true
  supportsWhileInAlways := true
  supportsNamedDisableLoopExit := true
  supportsBreakContinue := false
  supportsDoWhile := true
  timedForever := some .togglesWithTime
  fullCaseDirective := .ignored
  parallelCaseDirective := .ignored
  translateOff := .ignored
  blackboxAttribute := .executeBody
  supportsSimulation := true

def verilator4038 : ToolProfile where
  valueDomain := .twoStateZero
  initialValue := some .zero
  delays := .ignored
  outOfRange := some .modulo
  divisionByZero := some .zero
  initialNba := some .immediate
  conflicts := some .lastDriver
  unsizedBasedExtension := some .zero
  powerBaseContext := some .widenBeforePower
  triStateConflicts := some .booleanOr
  crossProcessNba := some .lastScheduled
  callableLocals := some .reinitializedPerCall
  callableRecursion := some .unsupported
  actualArgumentOrder := some .rightToLeft
  taskNbaOutput := some .immediateUpdate
  allowsZeroArgumentFunctions := true
  implicitNetPolicy := .allowScalar
  undeclaredProcedural := .reject
  allowsDuplicateWireDeclarations := true
  allowsConflictingWireRegDeclarations := false
  allowsLateNonAnsiPortDeclarations := true
  supportsDynamicLoopBounds := true
  supportsWhileInAlways := true
  supportsNamedDisableLoopExit := true
  supportsBreakContinue := true
  supportsDoWhile := true
  timedForever := some .delayErasedInLint
  fullCaseDirective := .assertionChecked
  parallelCaseDirective := .assertionChecked
  translateOff := .ignored
  blackboxAttribute := .executeBody
  supportsSimulation := true

def yosys051 : ToolProfile where
  valueDomain := .fourState
  initialValue := none
  delays := .ignored
  outOfRange := none
  divisionByZero := none
  initialNba := none
  conflicts := some .firstDriver
  unsizedBasedExtension := some .sign
  powerBaseContext := some .selfThenExtend
  triStateConflicts := some .firstDriver
  crossProcessNba := some .firstDriverConstant
  callableLocals := none
  callableRecursion := some .frontendCrash
  actualArgumentOrder := none
  taskNbaOutput := none
  allowsZeroArgumentFunctions := true
  implicitNetPolicy := .allowEvenWhenDisabled
  undeclaredProcedural := .inferScalarNet
  allowsDuplicateWireDeclarations := true
  allowsConflictingWireRegDeclarations := true
  allowsLateNonAnsiPortDeclarations := true
  supportsDynamicLoopBounds := false
  supportsWhileInAlways := false
  supportsNamedDisableLoopExit := false
  supportsBreakContinue := false
  supportsDoWhile := false
  timedForever := some .acceptedUnconnectedOutput
  fullCaseDirective := .synthesisAttribute
  parallelCaseDirective := .synthesisAttribute
  translateOff := .removedForSynthesis
  blackboxAttribute := .blackbox
  supportsSimulation := false

def selectBit (profile : ToolProfile) (word : Word) (index : Nat) : Option LogicVal :=
  match profile.outOfRange with
  | none => none
  | some .unknown => some (if index < word.width then word.bitAt index else .x)
  | some .modulo => some (word.bitAt (index % word.width))

def divideByZeroResult (profile : ToolProfile) (numerator : Word) : Option Word :=
  profile.divisionByZero.map fun behavior =>
    match behavior with
    | .unknown => Word.unknown numerator.width
    | .zero => Word.zero numerator.width

def initialRegisterValue (profile : ToolProfile) : Option LogicVal :=
  profile.initialValue.map fun behavior =>
    match behavior with
    | .unknown => .x
    | .zero => .zero

def observedDelay (profile : ToolProfile) (requested : Nat) : Option Nat :=
  match profile.delays with
  | .timed => some requested
  | .ignored => some 0

def conflictingDriverValue (profile : ToolProfile) : Option LogicVal :=
  profile.conflicts.map fun behavior =>
    match behavior with
    | .fourStateResolve => .x
    | .firstDriver => .zero
    | .lastDriver => .one

/-- Extension of an unsized based literal whose bit 31 is one. -/
def unsizedBasedHighBitValue (profile : ToolProfile) : Option Nat :=
  profile.unsizedBasedExtension.map fun behavior =>
    match behavior with
    | .zero => 0x0000000080000000
    | .sign => 0xffffffff80000000

/-- 16-bit result of `(-8'd2) ** 2` under the observed context policy. -/
def unsignedUnaryPowerSquare (profile : ToolProfile) : Option Nat :=
  profile.powerBaseContext.map fun behavior =>
    match behavior with
    | .selfThenExtend => 0x0004
    | .widenBeforePower => 0xfc04

/-- A simultaneous enabled 0 and enabled 1 tri-state driver. -/
def triStateConflictValue (profile : ToolProfile) : Option LogicVal :=
  profile.triStateConflicts.map fun behavior =>
    match behavior with
    | .fourStateResolve => .x
    | .booleanOr => .one
    | .firstDriver => .zero

/-- The result of two processes scheduling 0 then 1 for one NBA target. -/
def crossProcessNbaValue (profile : ToolProfile) : Option LogicVal :=
  profile.crossProcessNba.map fun behavior =>
    match behavior with
    | .firstScheduled => .zero
    | .lastScheduled => .one
    | .firstDriverConstant => .zero

/-- Value on the third static-local call after initialization on call one. -/
def thirdStaticCallValue (profile : ToolProfile) : Option Nat :=
  profile.callableLocals.map fun behavior =>
    match behavior with
    | .staticPersistent => 3
    | .reinitializedPerCall => 1

/-- Encoded actuals `(first, second)` for two side-effecting arguments. -/
def actualArgumentPairCode (profile : ToolProfile) : Option Nat :=
  profile.actualArgumentOrder.map fun behavior =>
    match behavior with
    | .leftToRight => 12
    | .rightToLeft => 21

/-- Encoded first observation of a nonblocking task output; 0x100 denotes X. -/
def taskNbaOutputValue (profile : ToolProfile) : Option Nat :=
  profile.taskNbaOutput.map fun behavior =>
    match behavior with
    | .copyBeforeUpdate => 0x100
    | .immediateUpdate => 0x06

/-- Whether an implicit net survives an explicit `default_nettype none`. -/
def acceptsImplicitNetWhenDisabled (profile : ToolProfile) : Bool :=
  match profile.implicitNetPolicy with
  | .allowScalar => false
  | .reject => false
  | .allowEvenWhenDisabled => true

/-- Whether an undeclared procedural assignment target is inferred as a scalar net. -/
def infersProceduralLvalue (profile : ToolProfile) : Bool :=
  match profile.undeclaredProcedural with
  | .reject => false
  | .inferScalarNet => true

/-- Encoded timed-forever observation: 0 = toggle, 1 = lint-only, 2 = unconnected. -/
def timedForeverCode (profile : ToolProfile) : Option Nat :=
  profile.timedForever.map fun behavior =>
    match behavior with
    | .togglesWithTime => 0
    | .delayErasedInLint => 1
    | .acceptedUnconnectedOutput => 2

/-- Encoded result of an overlapping case marked parallel_case. 0x100 denotes X. -/
def parallelCaseOverlapValue (profile : ToolProfile) : Option Nat :=
  match profile.parallelCaseDirective with
  | .ignored => some 1
  | .assertionChecked => some 1
  | .synthesisAttribute => some 0x100

def ten8 : Word :=
  { width := 8, bits := [.zero, .one, .zero, .one, .zero, .zero, .zero, .zero] }

/-- Runtime division by zero differs between the Baseline A simulators. -/
theorem divisionByZeroDiverges :
    divideByZeroResult icarusVerilog11 ten8 ≠
      divideByZeroResult verilator4038 ten8 := by
  decide

/-- Verilator aliases an out-of-range select modulo the vector width in this case. -/
theorem outOfRangeSelectDiverges :
    selectBit icarusVerilog11
        { width := 8, bits := [.one, .zero, .one, .zero, .zero, .one, .zero, .one] } 8 ≠
      selectBit verilator4038
        { width := 8, bits := [.one, .zero, .one, .zero, .zero, .one, .zero, .one] } 8 := by
  decide

/-- Procedure delay is observable in Icarus and erased by Verilator. -/
theorem delayDiverges : observedDelay icarusVerilog11 10 ≠ observedDelay verilator4038 10 := by
  decide

/-- Uninitialized storage is X in Icarus and zero in the Verilator model. -/
theorem initialRegisterDiverges :
    initialRegisterValue icarusVerilog11 ≠ initialRegisterValue verilator4038 := by
  decide

/-- A 0/1 conflict is resolved differently by all three studied tools. -/
theorem conflictingDriversDiverge :
    conflictingDriverValue icarusVerilog11 ≠ conflictingDriverValue verilator4038 ∧
      conflictingDriverValue verilator4038 ≠ conflictingDriverValue yosys051 := by
  decide

/-- Yosys sign-extends an unsized based literal that the simulators zero-extend. -/
theorem unsizedBasedExtensionDiverges :
    unsizedBasedHighBitValue icarusVerilog11 ≠
      unsizedBasedHighBitValue yosys051 := by
  decide

/-- Verilator widens unsigned unary-minus power bases before evaluation. -/
theorem unsignedUnaryPowerDiverges :
    unsignedUnaryPowerSquare icarusVerilog11 ≠
      unsignedUnaryPowerSquare verilator4038 := by
  decide

/-- A tri-state 0/1 conflict is X, OR-like 1, or first-driver 0. -/
theorem triStateConflictDiverges :
    triStateConflictValue icarusVerilog11 ≠
        triStateConflictValue verilator4038 ∧
      triStateConflictValue verilator4038 ≠
        triStateConflictValue yosys051 := by
  decide

/-- Separate-process NBA order is not shared across the Baseline A tools. -/
theorem crossProcessNbaDiverges :
    crossProcessNbaValue icarusVerilog11 ≠
        crossProcessNbaValue verilator4038 ∧
      crossProcessNbaValue verilator4038 ≠
        crossProcessNbaValue yosys051 := by
  decide

/-- Icarus preserves a static callable local; Verilator resets it per call. -/
theorem callableLocalLifetimeDiverges :
    thirdStaticCallValue icarusVerilog11 ≠
      thirdStaticCallValue verilator4038 := by
  decide

/-- The two simulators evaluate side-effecting actual arguments in opposite order. -/
theorem actualArgumentOrderDiverges :
    actualArgumentPairCode icarusVerilog11 ≠
      actualArgumentPairCode verilator4038 := by
  decide

/-- A nonblocking task output is copied as X in Icarus and updated in Verilator. -/
theorem taskNbaOutputDiverges :
    taskNbaOutputValue icarusVerilog11 ≠
      taskNbaOutputValue verilator4038 := by
  decide

/-- Icarus rejects implicit nets under default_nettype none; Yosys accepts them. -/
theorem defaultNettypeNoneDiverges :
    acceptsImplicitNetWhenDisabled icarusVerilog11 ≠
      acceptsImplicitNetWhenDisabled yosys051 := by
  decide

/-- Only Verilator accepts duplicate identical wire declarations in the probe set. -/
theorem duplicateWireDeclarationDiverges :
    icarusVerilog11.allowsDuplicateWireDeclarations ≠
      verilator4038.allowsDuplicateWireDeclarations := by
  decide

/-- Icarus rejects an undeclared procedural lvalue while Yosys infers a scalar net. -/
theorem proceduralLvalueInferenceDiverges :
    infersProceduralLvalue icarusVerilog11 ≠ infersProceduralLvalue yosys051 := by
  decide

/-- Dynamic loop bounds run in Icarus and are rejected by the Yosys synthesis profile. -/
theorem dynamicLoopSupportDiverges :
    icarusVerilog11.supportsDynamicLoopBounds ≠
      yosys051.supportsDynamicLoopBounds := by
  decide

/-- Named-block disable runs in simulation but is unsupported by Yosys. -/
theorem namedDisableLoopExitDiverges :
    icarusVerilog11.supportsNamedDisableLoopExit ≠
      yosys051.supportsNamedDisableLoopExit := by
  decide

/-- Verilator accepts break/continue while the tested Icarus and Yosys profiles do not. -/
theorem breakContinueSupportDiverges :
    verilator4038.supportsBreakContinue ≠
      yosys051.supportsBreakContinue := by
  decide

/-- Yosys accepts the timed forever loop syntactically but leaves the output unconnected. -/
theorem timedForeverDiverges :
    timedForeverCode icarusVerilog11 ≠ timedForeverCode yosys051 := by
  decide

/-- Yosys applies pragmas to synthesis while Icarus ignores them. -/
theorem fullCaseDirectiveDiverges :
    icarusVerilog11.fullCaseDirective ≠ yosys051.fullCaseDirective := by
  decide

/-- Yosys turns an overlapping parallel_case match into a don't-care value. -/
theorem parallelCaseSynthesisDiverges :
    parallelCaseOverlapValue icarusVerilog11 ≠
      parallelCaseOverlapValue yosys051 := by
  decide

/-- Yosys removes translate_off code; Icarus treats it as an ordinary comment. -/
theorem translateOffDiverges :
    icarusVerilog11.translateOff ≠ yosys051.translateOff := by
  decide

/-- Yosys honors blackbox; simulation executes the annotated module body. -/
theorem blackboxAttributeDiverges :
    icarusVerilog11.blackboxAttribute ≠ yosys051.blackboxAttribute := by
  decide

structure DifferentialExample where
  caseId : String
  profiles : List String
  observations : List (String × String)

def baselineExamples : List DifferentialExample :=
  [
    {
      caseId := "expr_01_divide_zero"
      profiles := ["iverilog-11.0", "verilator-4.038"]
      observations := [("iverilog-11.0", "xx"), ("verilator-4.038", "00")]
    },
    {
      caseId := "expr_02_out_of_range_select"
      profiles := ["iverilog-11.0", "verilator-4.038"]
      observations := [("iverilog-11.0", "x/xxxx"), ("verilator-4.038", "1/0101")]
    },
    {
      caseId := "net_01_multiple_driver"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "x"), ("verilator-4.038", "1"), ("yosys-0.51+46", "constant 0")]
    },
    {
      caseId := "arith_09_unsized_based_signbits"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "0000000080000000"),
          ("verilator-4.038", "0000000080000000"),
          ("yosys-0.51+46", "ffffffff80000000")]
    },
    {
      caseId := "arith_12_power_context"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "0004"), ("verilator-4.038", "fc04"),
          ("yosys-0.51+46", "0004")]
    },
    {
      caseId := "driver_02_tristate_resolution"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "x"), ("verilator-4.038", "1"),
          ("yosys-0.51+46", "first driver")]
    },
    {
      caseId := "driver_06_cross_process_nba"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "0"), ("verilator-4.038", "1"),
          ("yosys-0.51+46", "constant 0")]
    },
    {
      caseId := "func_03_static_auto_locals"
      profiles := ["iverilog-11.0", "verilator-4.038"]
      observations :=
        [("iverilog-11.0", "01,02,03"), ("verilator-4.038", "01,01,01")]
    },
    {
      caseId := "task_08_argument_order"
      profiles := ["iverilog-11.0", "verilator-4.038"]
      observations :=
        [("iverilog-11.0", "01,02"), ("verilator-4.038", "02,01")]
    },
    {
      caseId := "decl_02_default_nettype_none"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "rejected"), ("verilator-4.038", "rejected"),
          ("yosys-0.51+46", "01")]
    },
    {
      caseId := "decl_09_undeclared_procedural_lvalue"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "rejected"), ("verilator-4.038", "rejected"),
          ("yosys-0.51+46", "01")]
    },
    {
      caseId := "loop_05_dynamic_for"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "09"), ("verilator-4.038", "09"),
          ("yosys-0.51+46", "rejected: non-constant condition")]
    },
    {
      caseId := "loop_15_forever_delay"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "q=1 at time 7"), ("verilator-4.038", "delay erased"),
          ("yosys-0.51+46", "accepted, q unconnected")]
    },
    {
      caseId := "annot_02_parallel_case_variants"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "1"), ("verilator-4.038", "1"),
          ("yosys-0.51+46", "annotated outputs X")]
    },
    {
      caseId := "annot_03_translate_off"
      profiles := ["iverilog-11.0", "verilator-4.038", "yosys-0.51+46"]
      observations :=
        [("iverilog-11.0", "X"), ("verilator-4.038", "0"),
          ("yosys-0.51+46", "0")]
    }
  ]

end VerilogSemantics
