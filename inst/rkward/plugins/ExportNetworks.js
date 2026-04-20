// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!



function preprocess(is_preview){
	// add requirements etc. here
	echo("require(igraph)\n");	echo("require(rgexf)\n");
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

    var obj = getValue('exp_obj');
    var dir = getValue('exp_dir');
    var base = getValue('exp_base');
    var do_gexf = getValue('exp_gexf') == 'TRUE';
    var do_img = getValue('exp_img') == 'TRUE';
    var ext = getValue('exp_ext');
    var layout = getValue('exp_layout');
    var w = getValue('exp_w');
    var h = getValue('exp_h');
    var res = getValue('exp_res');

    echo('target_obj <- ' + obj + '\n');
    echo('out_dir <- "' + dir.replace(/\\/g, '/') + '"\n');
    echo('base_name <- "' + base + '"\n');

    echo('export_graph <- function(g, name_suffix) {\n');

    // GEXF Logic
    if (do_gexf) {
        echo('  require(rgexf)\n');
        echo('  gexf_path <- file.path(out_dir, paste0(base_name, name_suffix, ".gexf"))\n');
        echo('  gexf_obj <- rgexf::igraph.to.gexf(g)\n');
        echo('  rgexf::write.gexf(gexf_obj, output = gexf_path, encoding = "UTF-8")\n');
        echo('  cat("Exported GEXF:", gexf_path, "\\n")\n');
    }

    // Image Logic
    if (do_img) {
        echo('  img_path <- file.path(out_dir, paste0(base_name, name_suffix, ".' + ext + '"))\n');
        echo('  if ("' + ext + '" == "pdf") {\n');
        echo('    pdf(img_path, width = ' + w + '/' + res + ', height = ' + h + '/' + res + ')\n');
        echo('  } else if ("' + ext + '" == "svg") {\n');
        echo('    svg(img_path, width = ' + w + '/' + res + ', height = ' + h + '/' + res + ')\n');
        echo('  } else {\n');
        echo('    png(img_path, width = ' + w + ', height = ' + h + ', res = ' + res + ')\n');
        echo('  }\n');

        echo('  if(is.null(igraph::V(g)$size)) igraph::V(g)$size <- igraph::strength(g, mode="all") * 5 + 10\n');
        echo('  if(is.null(igraph::V(g)$color)) igraph::V(g)$color <- "lightblue"\n');
        echo('  edge_w <- igraph::E(g)$weight\n');
        echo('  if(!is.null(edge_w) && is.null(igraph::E(g)$width)) igraph::E(g)$width <- edge_w * 2\n');

        echo('  plot(g, vertex.label.cex = 0.8, edge.color = "gray50", layout = igraph::' + layout + ')\n');

        echo('  dev.off()\n');
        echo('  cat("Exported Image:", img_path, "\\n")\n');
    }
    echo('}\n\n');

    echo('if (inherits(target_obj, "igraph")) {\n');
    echo('  export_graph(target_obj, "")\n');
    echo('} else if (is.list(target_obj)) {\n');
    echo('  for (nm in names(target_obj)) {\n');
    echo('    if (inherits(target_obj[[nm]], "igraph")) {\n');
    echo('      export_graph(target_obj[[nm]], paste0("_", nm))\n');
    echo('    } else {\n');
    echo('      warning(paste("Skipping", nm, "- not an igraph object."))\n');
    echo('    }\n');
    echo('  }\n');
    echo('} else {\n');
    echo('  stop("The selected object is neither an igraph object nor a list of igraph objects.")\n');
    echo('}\n');
  
}

function printout(is_preview){
	// printout the results
	new Header(i18n("Export Networks results")).print();

    echo('rk.header("Network Export Results", level=2)\n');
  

}

