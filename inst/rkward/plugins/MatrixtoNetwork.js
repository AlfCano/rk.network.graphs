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
  
    var data = getValue('adj_data');
    var has_rn = getValue('adj_has_rn') == 'TRUE';
    var mode = getValue('adj_mode');
    var weighted = getValue('adj_weighted') == 'TRUE' ? 'TRUE' : 'NULL';
    var diag = getValue('adj_diag') == 'TRUE' ? 'TRUE' : 'FALSE';
    var layout = getValue('adj_layout');
    var save_name = getValue('adj_save');
  
    echo('require(igraph)\n');
    echo('mat_raw <- as.matrix(' + data + ')\n');
    if (has_rn) {
        echo('node_names <- mat_raw[, 1]\n');
        echo('mat_num <- apply(mat_raw[, -1, drop=FALSE], 2, as.numeric)\n');
        echo('rownames(mat_num) <- node_names\n');
        echo('colnames(mat_num) <- colnames(' + data + ')[-1]\n');
    } else {
        echo('mat_num <- apply(mat_raw, 2, as.numeric)\n');
    }
    echo('prev_net <- igraph::graph_from_adjacency_matrix(mat_num, mode="' + mode + '", weighted=' + weighted + ', diag=' + diag + ')\n');

    
      var hl_nodes = getValue('adj_hl_nodes');
      var base_col = getValue('adj_base_col');
      var hl_col = getValue('adj_hl_col');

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
      

    echo('igraph::V(prev_net)$size <- igraph::strength(prev_net, mode="all") * 5 + 10\n');
    if (weighted == 'TRUE') {
        echo('edge_w <- igraph::E(prev_net)$weight\n');
        echo('if(!is.null(edge_w)) igraph::E(prev_net)$width <- edge_w * 2\n');
    }
    echo('plot(prev_net, vertex.label.cex = 0.8, edge.color = "gray50", layout = igraph::' + layout + ')\n');
  
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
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
  
    var data = getValue('adj_data');
    var has_rn = getValue('adj_has_rn') == 'TRUE';
    var mode = getValue('adj_mode');
    var weighted = getValue('adj_weighted') == 'TRUE' ? 'TRUE' : 'NULL';
    var diag = getValue('adj_diag') == 'TRUE' ? 'TRUE' : 'FALSE';
    var layout = getValue('adj_layout');
    var save_name = getValue('adj_save');
  
    echo('mat_raw <- as.matrix(' + data + ')\n');

    if (has_rn) {
        echo('node_names <- mat_raw[, 1]\n');
        echo('mat_num <- apply(mat_raw[, -1, drop=FALSE], 2, as.numeric)\n');
        echo('rownames(mat_num) <- node_names\n');
        echo('colnames(mat_num) <- colnames(' + data + ')[-1]\n');
    } else {
        echo('mat_num <- apply(mat_raw, 2, as.numeric)\n');
        echo('rownames(mat_num) <- rownames(' + data + ')\n');
        echo('colnames(mat_num) <- colnames(' + data + ')\n');
    }

    echo('net_graph_adj <- igraph::graph_from_adjacency_matrix(mat_num, mode="' + mode + '", weighted=' + weighted + ', diag=' + diag + ')\n');

    // Inyectar atributos SWD al grafo
    
      var hl_nodes = getValue('adj_hl_nodes');
      var base_col = getValue('adj_base_col');
      var hl_col = getValue('adj_hl_col');

      echo('igraph::V(' + 'net_graph_adj' + ')$color <- "' + base_col + '"\n');
      echo('igraph::V(' + 'net_graph_adj' + ')$frame.color <- "gray60"\n');
      echo('igraph::V(' + 'net_graph_adj' + ')$label.font <- 1\n');
      echo('igraph::V(' + 'net_graph_adj' + ')$label.color <- "gray30"\n');

      if (hl_nodes !== '') {
          echo('hl_list <- trimws(unlist(strsplit("' + hl_nodes + '", ",")))\n');
          echo('hl_matches <- igraph::V(' + 'net_graph_adj' + ')$name %in% hl_list\n');
          echo('igraph::V(' + 'net_graph_adj' + ')$color[hl_matches] <- "' + hl_col + '"\n');
          echo('igraph::V(' + 'net_graph_adj' + ')$frame.color[hl_matches] <- "' + hl_col + '"\n');
          echo('igraph::V(' + 'net_graph_adj' + ')$label.font[hl_matches] <- 2\n');
          echo('igraph::V(' + 'net_graph_adj' + ')$label.color[hl_matches] <- "black"\n');
      }
      
  
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Matrix to Network results")).print();	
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
  
    var data = getValue('adj_data');
    var has_rn = getValue('adj_has_rn') == 'TRUE';
    var mode = getValue('adj_mode');
    var weighted = getValue('adj_weighted') == 'TRUE' ? 'TRUE' : 'NULL';
    var diag = getValue('adj_diag') == 'TRUE' ? 'TRUE' : 'FALSE';
    var layout = getValue('adj_layout');
    var save_name = getValue('adj_save');
  
    var w = getValue('adj_dev_w');
    var h = getValue('adj_dev_h');
    var res = getValue('adj_dev_res');

    echo('require(igraph)\n');
    echo('rk.header("Network Graph from Matrix", level=2)\n');

    echo('rk.graph.on(width=' + w + ', height=' + h + ', res=' + res + ')\n');
    echo('igraph::V(net_graph_adj)$size <- igraph::strength(net_graph_adj, mode="all") * 5 + 10\n');
    if (weighted == 'TRUE') {
        echo('edge_w <- igraph::E(net_graph_adj)$weight\n');
        echo('if(!is.null(edge_w)) igraph::E(net_graph_adj)$width <- edge_w * 2\n');
    }
    echo('plot(net_graph_adj, vertex.label.cex = 0.8, edge.color = "gray50", layout = igraph::' + layout + ')\n');
    echo('rk.graph.off()\n');
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var adjSave = getValue("adj_save");
		var adjSaveActive = getValue("adj_save.active");
		var adjSaveParent = getValue("adj_save.parent");
		// assign object to chosen environment
		if(adjSaveActive) {
			echo(".GlobalEnv$" + adjSave + " <- net_graph_adj\n");
		}	
	}

}

