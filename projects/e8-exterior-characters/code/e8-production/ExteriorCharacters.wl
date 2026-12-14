(* Read one degree at a time. Use E8Open[folder] to change data sets. *)
ClearAll[E8Open, ExteriorCharacter, ExteriorCoefficient, E8Row, E8Keys, E8Directory, E8Count, E8Degrees];
E8Open[folder_String] := Module[{dict,sol,stream},
  E8Directory = ExpandFileName[folder];
  dict = FileNameJoin[{E8Directory,"DictFile.bin"}];
  sol = FileNameJoin[{E8Directory,"SolFileE8.bin"}];
  E8Count = FileByteCount[dict]/8;
  E8Degrees = FileByteCount[sol]/(8 E8Count);
  If[!IntegerQ[E8Count] || !MemberQ[{6,120},E8Degrees],Return[$Failed]];
  stream = OpenRead[dict,BinaryFormat->True];
  E8Keys = Partition[BinaryReadList[stream,"UnsignedInteger8"],8];
  Close[stream];
  E8Degrees
];
E8Row[k_Integer] /; 1<=k<=E8Degrees := Module[{s,row},
  s = OpenRead[FileNameJoin[{E8Directory,"SolFileE8.bin"}],BinaryFormat->True];
  SetStreamPosition[s,8 E8Count (k-1)];
  row = BinaryReadList[s,"Integer64",E8Count,ByteOrdering->-1];
  Close[s];
  row
];
ExteriorCoefficient[k_Integer,a_List] /; Length[a]==8 && 1<=k<=E8Degrees :=
  Module[{pos=FirstPosition[E8Keys,a,Missing["Absent"],{1}],s,val},
    If[MissingQ[pos],Return[0]];
    s=OpenRead[FileNameJoin[{E8Directory,"SolFileE8.bin"}],BinaryFormat->True];
    SetStreamPosition[s,8 ((k-1) E8Count+First[pos]-1)];
    val=BinaryRead[s,"Integer64",ByteOrdering->-1];
    Close[s]; val
  ];
ExteriorCharacter[k_Integer,vars_List:Array[x,8]] /; Length[vars]==8 && 1<=k<=E8Degrees :=
  Module[{row=E8Row[k],idx},
    idx=Flatten[Position[row,Except[0],{1},Heads->False]];
    FromCoefficientRules[MapThread[Rule,{E8Keys[[idx]],row[[idx]]}],Array[E8Variable,8]] /.
      Thread[Array[E8Variable,8]->vars]
  ];
With[{dir=DirectoryName[$InputFileName]},
  If[FileExistsQ[FileNameJoin[{dir,"DictFile.bin"}]],E8Open[dir]]
];

