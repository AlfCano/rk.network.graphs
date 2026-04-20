// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
    function getColName(fullPath) {
        if (!fullPath) return '';
        if (fullPath.indexOf('$') > -1) {
            return fullPath.split('$')[1];
        } else if (fullPath.indexOf('[[') > -1) {
            var inner = fullPath.split('[[')[1].replace(']]', '');
            return inner.split('"').join('').split(String.fromCharCode(39)).join('');
        }
        return fullPath;
    }
  
    var data = getValue('rng_data');
    var idx1 = getColName(getValue('rng_idx1'));
    var idx2 = getColName(getValue('rng_idx2'));
    var fname = getColName(getValue('rng_file'));
    var cname = getColName(getValue('rng_code'));
    var diag = getValue('rng_diag') == 'TRUE';
    var save_name = getValue('rng_save');
    var layout = getValue('rng_layout');
  
    echo('require(IRanges)\nrequire(igraph)\n');
    echo('df <- ' + data + '\n');
    echo('ir <- IRanges::IRanges(df[["' + idx1 + '"]], df[["' + idx2 + '"]])\n');
    echo('fol <- IRanges::findOverlaps(ir)\n');
    echo('qh_file <- df[["' + fname + '"]][S4Vectors::queryHits(fol)]\n');
    echo('sh_file <- df[["' + fname + '"]][S4Vectors::subjectHits(fol)]\n');
    echo('i <- (qh_file == sh_file)\n');
    echo('coin <- table(df[["' + cname + '"]][S4Vectors::queryHits(fol)[i]], df[["' + cname + '"]][S4Vectors::subjectHits(fol)[i]])\n');
    if (!diag) echo('diag(coin) <- 0\n');
    echo('prev_net <- igraph::graph_from_adjacency_matrix(coin, mode="undirected", weighted=TRUE)\n');

    
      var hl_nodes = getValue('rng_hl_nodes');
      var base_col = getValue('rng_base_col');
      var hl_col = getValue('rng_hl_col');

      echo('igraph::V(' + 'prev_net' + ')$color <- "' + base_col + '"\n');
      echo('igraph::V(' + 'prev_net' + ')$frame.color <- "gray60"\n');
      echo('igraph::V(' + 'prev_net' + ')$label.font <- 1\n');
      echo('igraph::V(' + 'prev_net' + ')$label.color <- "gray30"\n');

      if (hl_nodes !== '') {
          echo('hl_list <- trimws(unlist(strsplit("' + hl_nodes + '", ",")))\n');
          echo('hl_matches <- igraph::V(' + 'prev_net' + ')$name %in% hl_list\n');
          echo('igraph::V(' + 'prev_net' + ')$color[hl_matches] <- "' + hl_col + '"\n');
          echo('igraph::V(' + 'prev_net' + ')$frame.color[hl_matches] <- "' + hl_col + '"\n');
          echo('igraph::V(' + 'prev_net' + ')$label.font[hl_matches] <- 2\n');
          echo('igraph::V(' + 'prev_net' + ')$label.color[hl_matches] <- "black"\n');
      }
      

    echo('plot(prev_net, edge.width = igraph::E(prev_net)$weight * 1.5, vertex.size = 25, vertex.label.cex = 0.8, layout = igraph::' + layout + ')\n');
  
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(IRanges)){stop(" + i18n("Preview not available, because package IRanges is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(IRanges)\n");
	}	if(is_preview) {
		echo("if(!base::require(igraph)){stop(" + i18n("Preview not available, because package igraph is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(igraph)\n");
	}
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

    function getColName(fullPath) {
        if (!fullPath) return '';
        if (fullPath.indexOf('$') > -1) {
            return fullPath.split('$')[1];
        } else if (fullPath.indexOf('[[') > -1) {
            var inner = fullPath.split('[[')[1].replace(']]', '');
            return inner.split('"').join('').split(String.fromCharCode(39)).join('');
        }
        return fullPath;
    }
  
    var data = getValue('rng_data');
    var idx1 = getColName(getValue('rng_idx1'));
    var idx2 = getColName(getValue('rng_idx2'));
    var fname = getColName(getValue('rng_file'));
    var cname = getColName(getValue('rng_code'));
    var diag = getValue('rng_diag') == 'TRUE';
    var save_name = getValue('rng_save');
    var layout = getValue('rng_layout');
  
    echo('df <- ' + data + '\n');
    echo('ir <- IRanges::IRanges(df[["' + idx1 + '"]], df[["' + idx2 + '"]])\n');
    echo('fol <- IRanges::findOverlaps(ir)\n');

    echo('qh_file <- df[["' + fname + '"]][S4Vectors::queryHits(fol)]\n');
    echo('sh_file <- df[["' + fname + '"]][S4Vectors::subjectHits(fol)]\n');
    echo('i <- (qh_file == sh_file)\n');

    echo('coin <- table(df[["' + cname + '"]][S4Vectors::queryHits(fol)[i]], df[["' + cname + '"]][S4Vectors::subjectHits(fol)[i]])\n');
    if (!diag) echo('diag(coin) <- 0\n');

    echo('net_graph_rng <- igraph::graph_from_adjacency_matrix(coin, mode="undirected", weighted=TRUE)\n');

    // Inyectar colores de SWD como atributos del grafo
    
      var hl_nodes = getValue('rng_hl_nodes');
      var base_col = getValue('rng_base_col');
      var hl_col = getValue('rng_hl_col');

      echo('igraph::V(' + 'net_graph_rng' + ')$color <- "' + base_col + '"\n');
      echo('igraph::V(' + 'net_graph_rng' + ')$frame.color <- "gray60"\n');
      echo('igraph::V(' + 'net_graph_rng' + ')$label.font <- 1\n');
      echo('igraph::V(' + 'net_graph_rng' + ')$label.color <- "gray30"\n');

      if (hl_nodes !== '') {
          echo('hl_list <- trimws(unlist(strsplit("' + hl_nodes + '", ",")))\n');
          echo('hl_matches <- igraph::V(' + 'net_graph_rng' + ')$name %in% hl_list\n');
          echo('igraph::V(' + 'net_graph_rng' + ')$color[hl_matches] <- "' + hl_col + '"\n');
          echo('igraph::V(' + 'net_graph_rng' + ')$frame.color[hl_matches] <- "' + hl_col + '"\n');
          echo('igraph::V(' + 'net_graph_rng' + ')$label.font[hl_matches] <- 2\n');
          echo('igraph::V(' + 'net_graph_rng' + ')$label.color[hl_matches] <- "black"\n');
      }
      
  
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Ranges to Network results")).print();	
	}
    function getColName(fullPath) {
        if (!fullPath) return '';
        if (fullPath.indexOf('$') > -1) {
            return fullPath.split('$')[1];
        } else if (fullPath.indexOf('[[') > -1) {
            var inner = fullPath.split('[[')[1].replace(']]', '');
            return inner.split('"').join('').split(String.fromCharCode(39)).join('');
        }
        return fullPath;
    }
  
    var data = getValue('rng_data');
    var idx1 = getColName(getValue('rng_idx1'));
    var idx2 = getColName(getValue('rng_idx2'));
    var fname = getColName(getValue('rng_file'));
    var cname = getColName(getValue('rng_code'));
    var diag = getValue('rng_diag') == 'TRUE';
    var save_name = getValue('rng_save');
    var layout = getValue('rng_layout');
  
    var w = getValue('rng_dev_w');
    var h = getValue('rng_dev_h');
    var res = getValue('rng_dev_res');

    echo('require(IRanges)\nrequire(igraph)\n');
    echo('rk.header("Network Graph from Ranges (QualCoder)", level=2)\n');
    echo('rk.print(coin)\n');

    echo('rk.graph.on(width=' + w + ', height=' + h + ', res=' + res + ')\n');
    echo('plot(net_graph_rng, edge.width = igraph::E(net_graph_rng)$weight * 1.5, vertex.size = 25, vertex.label.cex = 0.8, layout = igraph::' + layout + ')\n');
    echo('rk.graph.off()\n');
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var rngSave = getValue("rng_save");
		var rngSaveActive = getValue("rng_save.active");
		var rngSaveParent = getValue("rng_save.parent");
		// assign object to chosen environment
		if(rngSaveActive) {
			echo(".GlobalEnv$" + rngSave + " <- net_graph_rng\n");
		}	
	}

}

