program MvkProjAssistant;

uses Console;
uses FileSystem;
uses File;
uses Directory;
uses String;
uses Path;
uses CompoundString;
uses OS;
uses MemoryContext;

function PrintHelp(InvokedName: String): Void; begin
	Console::Print(InvokedName);
	Console::PrintLn(' [new <name> | build | run]');
end;

type ExitCode: enum as Int32; begin
	Success := 0,
	BadArguments := 1,
	DestinationFolderAlreadyExisted := 2,
	FileSystemOperationFailed := 3,
	MissingFiles := 4,
	LaceFailed := 5,
	Other := 20
end;

function Main(args: String*, argCount: Int32): Int32; begin
	var mc := MemoryContext::Create();

	if argCount < 2 then begin
		PrintHelp(args[0]);
		return ExitCode::BadArguments;
	end;

	if args[1].Equals('new') then begin
		if argCount != 3 then begin
			PrintHelp(args[0]);
			return ExitCode::BadArguments;
		end;

		if FileSystem::IsDirectory(args[2]) then begin
			Console::PrintLn('The project directory must not already exist.');
			return ExitCode::DestinationFolderAlreadyExisted;
		end;

		if !Directory::Create(args[2]) then begin
			Console::PrintLn('Failed to create target directory.');
			return ExitCode::FileSystemOperationFailed;
		end;

		var main := File::Create(mc own Path::Combine(args[2], 'main.ms'));

		if !main then begin
			mc.Destroy();
			Console::PrintLn('Failed to create main.ms.');
			return ExitCode::FileSystemOperationFailed;
		end;

		File::WriteString(main, 'program ');
		File::WriteString(main, mc own Path::GetFileNameWithoutExtension(args[2])); // In case user did something silly
		File::WriteLine(main, ';');

		File::WriteLine(main, '');
		File::WriteLine(main, 'uses Console;');
		File::WriteLine(main, '');

		File::WriteLine(main, 'function Main(args: String*, argCount: Int32): Int32;');
		File::WriteLine(main, 'begin');
		File::WriteLine(main, '    post 0;');
		File::WriteLine(main, '    ');
		File::WriteLine(main, '    Console::PrintLn(\'Hello, world!\');');
		File::WriteLine(main, 'end;');

		File::Close(main);

		mc.Destroy();
		return ExitCode::Success;
	end else if args[1].Equals('build') || args[1].Equals('run') then begin
		if !FileSystem::IsFile('main.ms') then begin
			Console::PrintLn('Must be in a project directory.');
			return ExitCode::MissingFiles;
		end;

		if OS::RunShellCommand('lace main.ms main') != 0 then begin
			Console::PrintLn('Build failed—see the error messages likely present above for more details.');
			return ExitCode::LaceFailed;
		end;

		if args[1].Equals('run') then return OS::RunShellCommand('./main');

		return ExitCode::Success;
	end;

	PrintHelp(args[0]);
	return ExitCode::BadArguments;
end;