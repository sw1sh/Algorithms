(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


(* none: implementation bodies are internal. The registry record is the public
   surface, and registryImplementation (Registry.wl) is the lookup table. *)


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[denseMatrixPairInstance]
PackageScoped[denseMatrixProductVerifier]
PackageScoped[matrixProductImplementations]
PackageScoped[strassenRecurse]


(* ::Section:: *)
(*UsageMessages*)


(* scoped symbols carry no usage messages *)


(* ::Section:: *)
(*Function Definitions*)


(* Dense matrix multiplication (WAR-P-000003): the subject of the repository's
   cross-machine study. This file sorts before Registry.wl, so the registry
   entry can reference the generator, the verifier and the implementation
   bodies defined here.

   Every implementation takes the encoded instance, the pair {a, b}, and gives
   the product. The pair is what the encoding legislates; a signature taking
   two separate matrices would not be the problem's input. *)


(* ---- WAR-ENC-DenseMatrixPair-v1 ---------------------------------------------

   A pair {a, b} of packed Real64 n x n matrices produced by a counter-based
   seeded generator. Instances are generated, never stored: the registry entry
   records this generator, and any language can reproduce the same bits from
   (n, seed), which is what makes the C and Python rows of the study comparable
   to the Wolfram Language rows.

   Spec, for element counter k running 0 .. 2 n^2 - 1 (a fills 0 .. n^2 - 1 in
   row-major order, b fills the rest):

     h = (k + seed * 2654435761) mod 2^32
     h = BitXor[h, BitShiftRight[h, 15]]
     h = (h * 747796405) mod 2^32
     h = BitXor[h, BitShiftRight[h, 13]]
     h = (h * 1103515245) mod 2^32
     h = BitXor[h, BitShiftRight[h, 16]]
     value = h * 2 / 2^32 - 1                    (uniform in [-1, 1))

   Both multipliers are below 2^31 and h is below 2^32, so every product stays
   below 2^63: the arithmetic is exact in machine integers here, in uint32
   wraparound in C, and in masked uint64 in NumPy. No language needs a
   bignum path and no language needs its own RNG. *)

denseMatrixPairHash[counters_] := Module[{h = counters},
	h = BitXor[h, BitShiftRight[h, 15]];
	h = Mod[h * 747796405, 2^32];
	h = BitXor[h, BitShiftRight[h, 13]];
	h = Mod[h * 1103515245, 2^32];
	BitXor[h, BitShiftRight[h, 16]]
]

denseMatrixPairInstance[n_Integer ? Positive] := denseMatrixPairInstance[n, 0]

denseMatrixPairInstance[n_Integer ? Positive, seed_Integer] := Module[{count = n^2, values},
	values = denseMatrixPairHash[
		Mod[Range[0, 2 n^2 - 1] + Mod[seed * 2654435761, 2^32], 2^32]
	] * (2. / 4294967296.) - 1.;
	values = Developer`ToPackedArray[values, Real];
	{ArrayReshape[Take[values, count], {n, n}], ArrayReshape[Drop[values, count], {n, n}]}
]


(* ---- verification ------------------------------------------------------------

   Relative Frobenius residual against the reference product. Three outcomes,
   not two: an implementation that reassociates the sums (Strassen, and every
   machine-searched scheme after it) rounds differently by construction, so a
   residual above the accuracy target but still tiny is reported as
   "NotConverged" rather than as a wrong answer. Below 10^-10 the result is
   accepted; above 10^-6 it is wrong. *)

denseMatrixProductVerifier[{a_ ? MatrixQ, b_ ? MatrixQ}, product_] := Module[{
	reference, residual
},
	If[! MatrixQ[product, NumericQ] ||
		Dimensions[product] =!= {Length[a], Last[Dimensions[b]]},
		Return[False]
	];
	reference = a . b;
	residual = Norm[product - reference, "Frobenius"] /
		Max[Norm[reference, "Frobenius"], $MachineEpsilon];
	Which[
		residual <= 10.^-10, True,
		residual <= 10.^-6, "NotConverged",
		True, False
	]
]


(* ---- WAR-I-matmul-wl-naive: the classical triple loop -------------------------

   Compiled to the virtual machine rather than to C: the study has to run on a
   bare pod with no compiler toolchain, and CompilationTarget -> "C" would
   silently degrade to interpreted evaluation there, which is a different
   implementation wearing the same identifier.

   The compiled functions are built on first use, not at load: compiling three
   kernels costs more than loading the whole paclet. *)

naiveCompiled := naiveCompiled = Compile[{{a, _Real, 2}, {b, _Real, 2}},
	Module[{rows = Length[a], columns = Last[Dimensions[b]], inner = Length[b], c, s},
		c = Table[0., {rows}, {columns}];
		Do[
			s = 0.;
			Do[s = s + a[[i, p]] * b[[p, j]], {p, inner}];
			c[[i, j]] = s,
			{i, rows}, {j, columns}
		];
		c
	],
	RuntimeOptions -> "Speed",
	CompilationTarget -> "WVM"
]

matmulNaive[{a_, b_}] := naiveCompiled[a, b]


(* ---- WAR-I-matmul-wl-blocked: the cache-blocked classical loop ---------------

   Same operation count, same asymptotic bound, different memory traffic. The
   block size is an argument because the right value is a property of the
   machine, not of the algorithm; the study measures it rather than trusting a
   constant.

   The default 64 is a cache argument, not a magic number: one 64 x 64 Real64
   block is 32 KB, which is the size of a typical L1 data cache, and the three
   blocks in flight are 96 KB, inside a typical 128 KB to 256 KB per-core L2. *)

$matrixProductBlockSize = 64

blockedCompiled := blockedCompiled = Compile[
	{{a, _Real, 2}, {b, _Real, 2}, {blockSize, _Integer}},
	Module[{
		rows = Length[a], columns = Last[Dimensions[b]], inner = Length[b],
		c, size, iLast, jLast, pLast, s
	},
		c = Table[0., {rows}, {columns}];
		size = Max[1, blockSize];
		Do[
			iLast = Min[i0 + size - 1, rows];
			jLast = Min[j0 + size - 1, columns];
			pLast = Min[p0 + size - 1, inner];
			Do[
				s = c[[i, j]];
				Do[s = s + a[[i, p]] * b[[p, j]], {p, p0, pLast}];
				c[[i, j]] = s,
				{i, i0, iLast}, {j, j0, jLast}
			],
			{i0, 1, rows, size}, {j0, 1, columns, size}, {p0, 1, inner, size}
		];
		c
	],
	RuntimeOptions -> "Speed",
	CompilationTarget -> "WVM"
]

matmulBlocked[{a_, b_}] := matmulBlocked[{a, b}, $matrixProductBlockSize]

matmulBlocked[{a_, b_}, blockSize_Integer ? Positive] := blockedCompiled[a, b, blockSize]


(* ---- WAR-I-matmul-wl-strassen: the recursive seven-multiply scheme ------------

   Exactly seven recursive multiplies per level, which is the whole content of
   the algorithm: eight would be the classical block recursion and would give
   back the cubic bound. The recursion is written with the base multiply passed
   in, so the seven-per-level property is directly countable (Tests/Registry/
   MatrixProduct.wlt counts it) and so the base case can be any product.

   Odd dimensions are handled once at the top by zero-padding to a size of the
   form threshold * 2^k: padding inside the recursion would change the multiply
   count per level, and the top-left n x n block of the padded product is the
   wanted product.

   The default threshold 128 keeps the recursion above the size where the 18
   matrix additions of a level cost more than the multiply they save; reported
   crossovers sit between 64 and 256 and are machine-dependent, so the
   threshold stays an argument. *)

$strassenThreshold = 128

strassenRecurse[dot_, a_, b_, threshold_] := Module[{
	n = Length[a], half, a11, a12, a21, a22, b11, b12, b21, b22,
	m1, m2, m3, m4, m5, m6, m7
},
	If[n <= threshold || OddQ[n], Return[dot[a, b]]];
	half = n / 2;
	{{a11, a12}, {a21, a22}} = quadrants[a, half];
	{{b11, b12}, {b21, b22}} = quadrants[b, half];
	m1 = strassenRecurse[dot, a11 + a22, b11 + b22, threshold];
	m2 = strassenRecurse[dot, a21 + a22, b11, threshold];
	m3 = strassenRecurse[dot, a11, b12 - b22, threshold];
	m4 = strassenRecurse[dot, a22, b21 - b11, threshold];
	m5 = strassenRecurse[dot, a11 + a12, b22, threshold];
	m6 = strassenRecurse[dot, a21 - a11, b11 + b12, threshold];
	m7 = strassenRecurse[dot, a12 - a22, b21 + b22, threshold];
	ArrayFlatten[{
		{m1 + m4 - m5 + m7, m3 + m5},
		{m2 + m4, m1 - m2 + m3 + m6}
	}]
]

quadrants[matrix_, half_] := {
	{matrix[[1 ;; half, 1 ;; half]], matrix[[1 ;; half, half + 1 ;; All]]},
	{matrix[[half + 1 ;; All, 1 ;; half]], matrix[[half + 1 ;; All, half + 1 ;; All]]}
}

matmulStrassen[{a_, b_}] := matmulStrassen[{a, b}, $strassenThreshold]

matmulStrassen[{a_, b_}, threshold_Integer ? Positive] := Module[{n = Length[a], size},
	If[n <= threshold, Return[a . b]];
	size = threshold;
	While[size < n, size = 2 size];
	If[size === n,
		strassenRecurse[Dot, a, b, threshold],
		Take[
			strassenRecurse[Dot, PadRight[a, {size, size}], PadRight[b, {size, size}], threshold],
			n, n
		]
	]
]


(* ---- WAR-I-matmul-wl-dot: the kernel product ---------------------------------

   One Wolfram Language call, a different machine-vendor library underneath on
   every machine: Accelerate and the AMX coprocessor on Apple silicon, OpenBLAS
   elsewhere. That is a cross-machine story on its own, and it is the reason
   this identifier is Provenance "Imported" rather than an algorithm claim. *)

matmulDot[{a_, b_}] := a . b


matrixProductImplementations = <|
	"WAR-I-matmul-wl-naive" -> matmulNaive,
	"WAR-I-matmul-wl-blocked" -> matmulBlocked,
	"WAR-I-matmul-wl-strassen" -> matmulStrassen,
	"WAR-I-matmul-wl-dot" -> matmulDot
|>
