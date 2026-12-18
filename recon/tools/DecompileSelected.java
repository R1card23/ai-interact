// Batch-decompile selected functions from the currently open Ghidra program.
// Args: [0] worklist TSV (address<TAB>class<TAB>method), [1] output directory
// Headless: analyzeHeadless <projdir> <projname> -process GameAssembly.dll -noanalysis -readOnly \
//            -postScript DecompileSelected.java worklist.tsv outdir
import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.util.task.ConsoleTaskMonitor;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;

public class DecompileSelected extends GhidraScript {
    public void run() throws Exception {
        String[] args = getScriptArgs();
        if (args.length < 2) { println("usage: DecompileSelected.java <worklist.tsv> <outdir>"); return; }
        Path outDir = Paths.get(args[1]);
        Files.createDirectories(outDir);
        DecompInterface ifc = new DecompInterface();
        ifc.toggleCCode(true);
        ifc.toggleSyntaxTree(true);
        if (!ifc.openProgram(currentProgram)) { println("decompiler open failed: " + ifc.getLastMessage()); return; }
        int ok = 0, failed = 0, missing = 0;
        List<String> lines = Files.readAllLines(Paths.get(args[0]), StandardCharsets.UTF_8);
        if (lines.isEmpty()) { println("empty worklist"); return; }
        if (lines.get(0).startsWith("address\t")) lines = lines.subList(1, lines.size());
        for (String line : lines) {
            String[] p = line.split("\t", 3);
            if (p.length < 3) continue;
            Address a;
            try { a = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(p[0]); }
            catch (Exception e) { println("bad address: " + p[0]); failed++; continue; }
            Function fn = getFunctionAt(a);
            if (fn == null) fn = getFunctionContaining(a);
            if (fn == null) { missing++; continue; }
            String safeClass = p[1].replaceAll("[^A-Za-z0-9_.`]", "_");
            String safeName = p[2].replaceAll("[^A-Za-z0-9_.`]", "_");
            Path out = outDir.resolve(safeClass + "__" + safeName + "_" + p[0].replace("0x", "") + ".c");
            StringBuilder sb = new StringBuilder();
            sb.append("// class: ").append(p[1]).append("\n// method: ").append(p[2]).append("\n// seed address: ").append(p[0]).append("\n");
            DecompileResults r = ifc.decompileFunction(fn, 180, monitor);
            if (r != null && r.decompileCompleted()) {
                sb.append("// function: ").append(fn.getName()).append(" @ ").append(fn.getEntryPoint()).append("\n\n");
                sb.append(r.getDecompiledFunction().getC());
                ok++;
            } else {
                sb.append("// DECOMPILE FAILED: ").append(r == null ? "null" : r.getErrorMessage()).append("\n");
                failed++;
            }
            Files.write(out, sb.toString().getBytes(StandardCharsets.UTF_8));
        }
        println("DecompileSelected: ok=" + ok + " failed=" + failed + " missingFunction=" + missing);
        ifc.dispose();
    }
}
