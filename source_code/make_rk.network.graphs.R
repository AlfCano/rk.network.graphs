local({
  # =========================================================================================
  # 1. Metadatos y Configuración
  # =========================================================================================
  require(rkwarddev)
  rkwarddev.required("0.10-3")

  package_about <- rk.XML.about(
    name = "rk.network.graphs",
    author = person(
      given = "Alfonso",
      family = "Cano Robles",
      email = "alfonso.cano@correo.buap.mx",
      role = c("aut", "cre")
    ),
    about = list(
      desc = "RKWard Plugin Suite for generating and exporting Network Graphs. Includes SWD coloring, multiple layouts, and Graphics Device control.",
      version = "0.0.1",
      url = "https://github.com/AlfCano/rk.network.graphs",
      license = "GPL (>= 3)"
    )
  )

  common_hierarchy <- list("plots", "Network Graphs")

  # =========================================================================================
  # 2. Funciones Auxiliares (Helpers)
  # =========================================================================================
  js_parse_helper <- "
    function getColName(fullPath) {
        if (!fullPath) return '';
        if (fullPath.indexOf('$') > -1) {
            return fullPath.split('$')[1];
        } else if (fullPath.indexOf('[[') > -1) {
            var inner = fullPath.split('[[')[1].replace(']]', '');
            return inner.split('\"').join('').split(String.fromCharCode(39)).join('');
        }
        return fullPath;
    }
  "

  # Helper para Algoritmos de Distribución (Layouts)
  make_layout_dropdown <- function(id_name) {
      rk.XML.dropdown("Plot Layout Algorithm", options = list(
          "Auto / Nicely (layout_nicely)" = list(val = "layout_nicely", chk = TRUE),
          "Fruchterman-Reingold (Force-directed)" = list(val = "layout_with_fr"),
          "Kamada-Kawai (Spring-based)" = list(val = "layout_with_kk"),
          "Circle (layout_in_circle)" = list(val = "layout_in_circle"),
          "Star (layout_as_star)" = list(val = "layout_as_star"),
          "Grid (layout_on_grid)" = list(val = "layout_on_grid"),
          "Sphere (layout_on_sphere)" = list(val = "layout_on_sphere"),
          "Graphopt (layout_with_graphopt)" = list(val = "layout_with_graphopt"),
          "MDS (Multidimensional Scaling)" = list(val = "layout_with_mds")
      ), id.name = id_name)
  }

  # Helper para UI de Storytelling with Data
  make_swd_ui <- function(prefix) {
      rk.XML.frame(label = "Storytelling with Data (Highlighting)",
          rk.XML.input("Nodes to Highlight (comma separated, e.g. NodeA, NodeB)", id.name = paste0(prefix, "_hl_nodes")),
          rk.XML.row(
              rk.XML.dropdown("Base Color", options = list(
                  "SWD Light Gray (#E0E0E0)" = list(val="#E0E0E0", chk=TRUE), "Light Blue" = list(val="lightblue"), "White" = list(val="white")
              ), id.name = paste0(prefix, "_base_col")),
              rk.XML.dropdown("Highlight Color", options = list(
                  "SWD Orange (#FF7F0E)" = list(val="#FF7F0E", chk=TRUE), "SWD Blue (#1F77B4)" = list(val="#1F77B4"), "SWD Red (#941100)" = list(val="#941100"), "Green" = list(val="green")
              ), id.name = paste0(prefix, "_hl_col"))
          )
      )
  }

  # Helper para Lógica JS de SWD
  make_swd_js <- function(prefix, graph_var) {
      paste0("
      var hl_nodes = getValue('", prefix, "_hl_nodes');
      var base_col = getValue('", prefix, "_base_col');
      var hl_col = getValue('", prefix, "_hl_col');

      echo('igraph::V(' + ", graph_var, " + ')$color <- \"' + base_col + '\"\\n');
      echo('igraph::V(' + ", graph_var, " + ')$frame.color <- \"gray60\"\\n');
      echo('igraph::V(' + ", graph_var, " + ')$label.font <- 1\\n');
      echo('igraph::V(' + ", graph_var, " + ')$label.color <- \"gray30\"\\n');

      if (hl_nodes !== '') {
          echo('hl_list <- trimws(unlist(strsplit(\"' + hl_nodes + '\", \",\")))\\n');
          echo('hl_matches <- igraph::V(' + ", graph_var, " + ')$name %in% hl_list\\n');
          echo('igraph::V(' + ", graph_var, " + ')$color[hl_matches] <- \"' + hl_col + '\"\\n');
          echo('igraph::V(' + ", graph_var, " + ')$frame.color[hl_matches] <- \"' + hl_col + '\"\\n');
          echo('igraph::V(' + ", graph_var, " + ')$label.font[hl_matches] <- 2\\n');
          echo('igraph::V(' + ", graph_var, " + ')$label.color[hl_matches] <- \"black\"\\n');
      }
      ")
  }

  # NUEVO: Helper para Pestaña de Dispositivo Gráfico
  make_device_tab <- function(prefix, initial_save) {
      rk.XML.col(
        rk.XML.frame(label = "Graphics Device (Output Window)",
          rk.XML.row(
              rk.XML.spinbox(label = "Width (px)", id.name = paste0(prefix, "_dev_w"), min = 100, max = 4000, initial = 800),
              rk.XML.spinbox(label = "Height (px)", id.name = paste0(prefix, "_dev_h"), min = 100, max = 4000, initial = 800),
              rk.XML.spinbox(label = "Resolution (ppi)", id.name = paste0(prefix, "_dev_res"), min = 50, max = 600, initial = 120)
          )
        ),
        rk.XML.saveobj("Save igraph object as", chk = TRUE, initial = initial_save, id.name = paste0(prefix, "_save")),
        rk.XML.preview(mode = "plot")
      )
  }

  # =========================================================================================
  # COMPONENTE 1: Ranges to Network
  # =========================================================================================
  help_rng <- rk.rkh.doc(title = rk.rkh.title("Ranges to Network"), summary = rk.rkh.summary("Genera una red a partir de rangos solapados usando IRanges."))

  var_sel_rng <- rk.XML.varselector(id.name = "var_sel_rng")
  rng_data  <- rk.XML.varslot("QualCoder Dataframe", source = var_sel_rng, required = TRUE, classes = "data.frame", id.name = "rng_data")
  rng_idx1  <- rk.XML.varslot("Start Index (index1)", source = var_sel_rng, required = TRUE, id.name = "rng_idx1")
  rng_idx2  <- rk.XML.varslot("End Index (index2)", source = var_sel_rng, required = TRUE, id.name = "rng_idx2")
  rng_file  <- rk.XML.varslot("File / Document ID (filename)", source = var_sel_rng, required = TRUE, id.name = "rng_file")
  rng_code  <- rk.XML.varslot("Node / Code Name (codename)", source = var_sel_rng, required = TRUE, id.name = "rng_code")

  rng_diag  <- rk.XML.cbox("Include Self-Loops (Diagonal > 0)", value = "TRUE", chk = FALSE, id.name = "rng_diag")

  tab_rng_data <- rk.XML.row(var_sel_rng, rk.XML.col(rng_data, rk.XML.frame(rng_idx1, rng_idx2, rng_file, rng_code, label="QualCoder Variables"), rng_diag))
  tab_rng_aes  <- rk.XML.col(make_layout_dropdown("rng_layout"), make_swd_ui("rng"), rk.XML.stretch())
  tab_rng_dev  <- make_device_tab("rng", "net_graph_rng")

  dialog_rng <- rk.XML.dialog(label = "Ranges to Network", child = rk.XML.tabbook(tabs = list("Data & Variables" = tab_rng_data, "Aesthetics" = tab_rng_aes, "Graphics Device" = tab_rng_dev)))

  js_body_rng <- "
    var data = getValue('rng_data');
    var idx1 = getColName(getValue('rng_idx1'));
    var idx2 = getColName(getValue('rng_idx2'));
    var fname = getColName(getValue('rng_file'));
    var cname = getColName(getValue('rng_code'));
    var diag = getValue('rng_diag') == 'TRUE';
    var save_name = getValue('rng_save');
    var layout = getValue('rng_layout');
  "

  js_calc_rng <- paste0(js_parse_helper, js_body_rng, "
    echo('df <- ' + data + '\\n');
    echo('ir <- IRanges::IRanges(df[[\"' + idx1 + '\"]], df[[\"' + idx2 + '\"]])\\n');
    echo('fol <- IRanges::findOverlaps(ir)\\n');

    echo('qh_file <- df[[\"' + fname + '\"]][S4Vectors::queryHits(fol)]\\n');
    echo('sh_file <- df[[\"' + fname + '\"]][S4Vectors::subjectHits(fol)]\\n');
    echo('i <- (qh_file == sh_file)\\n');

    echo('coin <- table(df[[\"' + cname + '\"]][S4Vectors::queryHits(fol)[i]], df[[\"' + cname + '\"]][S4Vectors::subjectHits(fol)[i]])\\n');
    if (!diag) echo('diag(coin) <- 0\\n');

    echo('net_graph_rng <- igraph::graph_from_adjacency_matrix(coin, mode=\"undirected\", weighted=TRUE)\\n');

    // Inyectar colores de SWD como atributos del grafo
    ", make_swd_js("rng", "'net_graph_rng'"), "
  ")

  js_print_rng <- paste0(js_parse_helper, js_body_rng, "
    var w = getValue('rng_dev_w');
    var h = getValue('rng_dev_h');
    var res = getValue('rng_dev_res');

    echo('require(IRanges)\\nrequire(igraph)\\n');
    echo('rk.header(\"Network Graph from Ranges (QualCoder)\", level=2)\\n');
    echo('rk.print(coin)\\n');

    echo('rk.graph.on(width=' + w + ', height=' + h + ', res=' + res + ')\\n');
    echo('plot(net_graph_rng, edge.width = igraph::E(net_graph_rng)$weight * 1.5, vertex.size = 25, vertex.label.cex = 0.8, layout = igraph::' + layout + ')\\n');
    echo('rk.graph.off()\\n');
  ")

  js_prev_rng <- paste0(js_parse_helper, js_body_rng, "
    echo('require(IRanges)\\nrequire(igraph)\\n');
    echo('df <- ' + data + '\\n');
    echo('ir <- IRanges::IRanges(df[[\"' + idx1 + '\"]], df[[\"' + idx2 + '\"]])\\n');
    echo('fol <- IRanges::findOverlaps(ir)\\n');
    echo('qh_file <- df[[\"' + fname + '\"]][S4Vectors::queryHits(fol)]\\n');
    echo('sh_file <- df[[\"' + fname + '\"]][S4Vectors::subjectHits(fol)]\\n');
    echo('i <- (qh_file == sh_file)\\n');
    echo('coin <- table(df[[\"' + cname + '\"]][S4Vectors::queryHits(fol)[i]], df[[\"' + cname + '\"]][S4Vectors::subjectHits(fol)[i]])\\n');
    if (!diag) echo('diag(coin) <- 0\\n');
    echo('prev_net <- igraph::graph_from_adjacency_matrix(coin, mode=\"undirected\", weighted=TRUE)\\n');

    ", make_swd_js("rng", "'prev_net'"), "

    echo('plot(prev_net, edge.width = igraph::E(prev_net)$weight * 1.5, vertex.size = 25, vertex.label.cex = 0.8, layout = igraph::' + layout + ')\\n');
  ")

  comp_rng <- rk.plugin.component("Ranges to Network", xml = list(dialog = dialog_rng), js = list(require = c("IRanges", "igraph"), calculate = js_calc_rng, printout = js_print_rng, preview = js_prev_rng), hierarchy = common_hierarchy, rkh = list(help = help_rng))


  # =========================================================================================
  # COMPONENTE 2: Matrix to Network
  # =========================================================================================
  help_adj <- rk.rkh.doc(title = rk.rkh.title("Matrix to Network"), summary = rk.rkh.summary("Convierte una matriz de adyacencia o coocurrencia en una red."))

  var_sel_adj <- rk.XML.varselector(id.name = "var_sel_adj")
  adj_data  <- rk.XML.varslot("Co-occurrence Matrix/Dataframe", source = var_sel_adj, required = TRUE, id.name = "adj_data")
  adj_has_rn <- rk.XML.cbox("First column contains Node Names (Row names)", value = "TRUE", chk = TRUE, id.name = "adj_has_rn")

  adj_mode <- rk.XML.dropdown("Graph Mode", options = list("Undirected" = list(val = "undirected", chk = TRUE), "Directed" = list(val = "directed"), "Max" = list(val = "max")), id.name = "adj_mode")
  adj_weighted <- rk.XML.cbox("Weighted Graph", value = "TRUE", chk = TRUE, id.name = "adj_weighted")
  adj_diag <- rk.XML.cbox("Include Diagonals (Self-loops)", value = "TRUE", chk = FALSE, id.name = "adj_diag")

  tab_adj_in   <- rk.XML.row(var_sel_adj, rk.XML.col(adj_data, adj_has_rn, rk.XML.frame(adj_mode, adj_weighted, adj_diag, label="Graph Options")))
  tab_adj_aes  <- rk.XML.col(make_layout_dropdown("adj_layout"), make_swd_ui("adj"), rk.XML.stretch())
  tab_adj_dev  <- make_device_tab("adj", "net_graph_adj")

  dialog_adj <- rk.XML.dialog(label = "Matrix to Network", child = rk.XML.tabbook(tabs = list("Input & Options" = tab_adj_in, "Aesthetics" = tab_adj_aes, "Graphics Device" = tab_adj_dev)))

  js_body_adj <- "
    var data = getValue('adj_data');
    var has_rn = getValue('adj_has_rn') == 'TRUE';
    var mode = getValue('adj_mode');
    var weighted = getValue('adj_weighted') == 'TRUE' ? 'TRUE' : 'NULL';
    var diag = getValue('adj_diag') == 'TRUE' ? 'TRUE' : 'FALSE';
    var layout = getValue('adj_layout');
    var save_name = getValue('adj_save');
  "

  js_calc_adj <- paste0(js_parse_helper, js_body_adj, "
    echo('mat_raw <- as.matrix(' + data + ')\\n');

    if (has_rn) {
        echo('node_names <- mat_raw[, 1]\\n');
        echo('mat_num <- apply(mat_raw[, -1, drop=FALSE], 2, as.numeric)\\n');
        echo('rownames(mat_num) <- node_names\\n');
        echo('colnames(mat_num) <- colnames(' + data + ')[-1]\\n');
    } else {
        echo('mat_num <- apply(mat_raw, 2, as.numeric)\\n');
        echo('rownames(mat_num) <- rownames(' + data + ')\\n');
        echo('colnames(mat_num) <- colnames(' + data + ')\\n');
    }

    echo('net_graph_adj <- igraph::graph_from_adjacency_matrix(mat_num, mode=\"' + mode + '\", weighted=' + weighted + ', diag=' + diag + ')\\n');

    // Inyectar atributos SWD al grafo
    ", make_swd_js("adj", "'net_graph_adj'"), "
  ")

  js_print_adj <- paste0(js_parse_helper, js_body_adj, "
    var w = getValue('adj_dev_w');
    var h = getValue('adj_dev_h');
    var res = getValue('adj_dev_res');

    echo('require(igraph)\\n');
    echo('rk.header(\"Network Graph from Matrix\", level=2)\\n');

    echo('rk.graph.on(width=' + w + ', height=' + h + ', res=' + res + ')\\n');
    echo('igraph::V(net_graph_adj)$size <- igraph::strength(net_graph_adj, mode=\"all\") * 5 + 10\\n');
    if (weighted == 'TRUE') {
        echo('edge_w <- igraph::E(net_graph_adj)$weight\\n');
        echo('if(!is.null(edge_w)) igraph::E(net_graph_adj)$width <- edge_w * 2\\n');
    }
    echo('plot(net_graph_adj, vertex.label.cex = 0.8, edge.color = \"gray50\", layout = igraph::' + layout + ')\\n');
    echo('rk.graph.off()\\n');
  ")

  js_prev_adj <- paste0(js_parse_helper, js_body_adj, "
    echo('require(igraph)\\n');
    echo('mat_raw <- as.matrix(' + data + ')\\n');
    if (has_rn) {
        echo('node_names <- mat_raw[, 1]\\n');
        echo('mat_num <- apply(mat_raw[, -1, drop=FALSE], 2, as.numeric)\\n');
        echo('rownames(mat_num) <- node_names\\n');
        echo('colnames(mat_num) <- colnames(' + data + ')[-1]\\n');
    } else {
        echo('mat_num <- apply(mat_raw, 2, as.numeric)\\n');
    }
    echo('prev_net <- igraph::graph_from_adjacency_matrix(mat_num, mode=\"' + mode + '\", weighted=' + weighted + ', diag=' + diag + ')\\n');

    ", make_swd_js("adj", "'prev_net'"), "

    echo('igraph::V(prev_net)$size <- igraph::strength(prev_net, mode=\"all\") * 5 + 10\\n');
    if (weighted == 'TRUE') {
        echo('edge_w <- igraph::E(prev_net)$weight\\n');
        echo('if(!is.null(edge_w)) igraph::E(prev_net)$width <- edge_w * 2\\n');
    }
    echo('plot(prev_net, vertex.label.cex = 0.8, edge.color = \"gray50\", layout = igraph::' + layout + ')\\n');
  ")

  comp_adj <- rk.plugin.component("Matrix to Network", xml = list(dialog = dialog_adj), js = list(require = c("igraph"), calculate = js_calc_adj, printout = js_print_adj, preview = js_prev_adj), hierarchy = common_hierarchy, rkh = list(help = help_adj))

  # =========================================================================================
  # COMPONENTE 3: Export Networks (GEXF / Images)
  # =========================================================================================
  help_exp <- rk.rkh.doc(title = rk.rkh.title("Export Networks"), summary = rk.rkh.summary("Exporta objetos igraph (individuales o en lista) a GEXF o imágenes."))

  var_sel_exp <- rk.XML.varselector(id.name = "var_sel_exp")
  exp_obj  <- rk.XML.varslot("Target object (igraph or List)", source = var_sel_exp, required = TRUE, id.name = "exp_obj")

  exp_dir  <- rk.XML.browser("Output Directory", type = "dir", required = TRUE, id.name = "exp_dir")
  exp_base <- rk.XML.input("Base File Name", initial = "network", required = TRUE, id.name = "exp_base")

  exp_gexf <- rk.XML.cbox("Export as GEXF (for Gephi)", value = "TRUE", chk = TRUE, id.name = "exp_gexf")

  exp_img  <- rk.XML.cbox("Export as Image", value = "TRUE", chk = FALSE, id.name = "exp_img")
  exp_ext  <- rk.XML.dropdown("Image Format", options = list("PNG" = list(val="png", chk=TRUE), "PDF" = list(val="pdf"), "SVG" = list(val="svg")), id.name = "exp_ext")

  exp_w   <- rk.XML.spinbox("Width (px)", id.name = "exp_w", min = 100, max = 8000, initial = 1920)
  exp_h   <- rk.XML.spinbox("Height (px)", id.name = "exp_h", min = 100, max = 8000, initial = 1080)
  exp_res <- rk.XML.spinbox("Resolution (dpi)", id.name = "exp_res", min = 50, max = 600, initial = 300)

  tab_exp_in   <- rk.XML.row(var_sel_exp, rk.XML.col(exp_obj, rk.XML.frame(exp_dir, exp_base, label="Destination")))
  tab_exp_opts <- rk.XML.col(
      rk.XML.frame(exp_gexf, label="Gephi"),
      rk.XML.frame(exp_img, exp_ext, make_layout_dropdown("exp_layout"), rk.XML.row(exp_w, exp_h, exp_res), label="Image Export")
  )

  dialog_exp <- rk.XML.dialog(label = "Export Networks", child = rk.XML.tabbook(tabs = list("Input & Destination" = tab_exp_in, "Export Options" = tab_exp_opts)))

  js_calc_exp <- "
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

    echo('target_obj <- ' + obj + '\\n');
    echo('out_dir <- \"' + dir.replace(/\\\\/g, '/') + '\"\\n');
    echo('base_name <- \"' + base + '\"\\n');

    echo('export_graph <- function(g, name_suffix) {\\n');

    // GEXF Logic
    if (do_gexf) {
        echo('  require(rgexf)\\n');
        echo('  gexf_path <- file.path(out_dir, paste0(base_name, name_suffix, \".gexf\"))\\n');
        echo('  gexf_obj <- rgexf::igraph.to.gexf(g)\\n');
        echo('  rgexf::write.gexf(gexf_obj, output = gexf_path, encoding = \"UTF-8\")\\n');
        echo('  cat(\"Exported GEXF:\", gexf_path, \"\\\\n\")\\n');
    }

    // Image Logic
    if (do_img) {
        echo('  img_path <- file.path(out_dir, paste0(base_name, name_suffix, \".' + ext + '\"))\\n');
        echo('  if (\"' + ext + '\" == \"pdf\") {\\n');
        echo('    pdf(img_path, width = ' + w + '/' + res + ', height = ' + h + '/' + res + ')\\n');
        echo('  } else if (\"' + ext + '\" == \"svg\") {\\n');
        echo('    svg(img_path, width = ' + w + '/' + res + ', height = ' + h + '/' + res + ')\\n');
        echo('  } else {\\n');
        echo('    png(img_path, width = ' + w + ', height = ' + h + ', res = ' + res + ')\\n');
        echo('  }\\n');

        echo('  if(is.null(igraph::V(g)$size)) igraph::V(g)$size <- igraph::strength(g, mode=\"all\") * 5 + 10\\n');
        echo('  if(is.null(igraph::V(g)$color)) igraph::V(g)$color <- \"lightblue\"\\n');
        echo('  edge_w <- igraph::E(g)$weight\\n');
        echo('  if(!is.null(edge_w) && is.null(igraph::E(g)$width)) igraph::E(g)$width <- edge_w * 2\\n');

        echo('  plot(g, vertex.label.cex = 0.8, edge.color = \"gray50\", layout = igraph::' + layout + ')\\n');

        echo('  dev.off()\\n');
        echo('  cat(\"Exported Image:\", img_path, \"\\\\n\")\\n');
    }
    echo('}\\n\\n');

    echo('if (inherits(target_obj, \"igraph\")) {\\n');
    echo('  export_graph(target_obj, \"\")\\n');
    echo('} else if (is.list(target_obj)) {\\n');
    echo('  for (nm in names(target_obj)) {\\n');
    echo('    if (inherits(target_obj[[nm]], \"igraph\")) {\\n');
    echo('      export_graph(target_obj[[nm]], paste0(\"_\", nm))\\n');
    echo('    } else {\\n');
    echo('      warning(paste(\"Skipping\", nm, \"- not an igraph object.\"))\\n');
    echo('    }\\n');
    echo('  }\\n');
    echo('} else {\\n');
    echo('  stop(\"The selected object is neither an igraph object nor a list of igraph objects.\")\\n');
    echo('}\\n');
  "

  js_print_exp <- "
    echo('rk.header(\"Network Export Results\", level=2)\\n');
  "

  comp_exp <- rk.plugin.component("Export Networks", xml = list(dialog = dialog_exp), js = list(require = c("igraph", "rgexf"), calculate = js_calc_exp, printout = js_print_exp), hierarchy = common_hierarchy, rkh = list(help = help_exp))

  # =========================================================================================
  # CONSTRUCCIÓN DEL ESQUELETO
  # =========================================================================================

  rk.plugin.skeleton(
    about = package_about,
    path = ".",
    xml = list(dialog = dialog_rng),
    js = list(require = c("IRanges", "igraph"), calculate = js_calc_rng, printout = js_print_rng, preview = js_prev_rng),
    rkh = list(help = help_rng),
    components = list(comp_adj, comp_exp),
    pluginmap = list(name = "Ranges to Network", hierarchy = common_hierarchy),
    create = c("pmap", "xml", "js", "desc", "rkh"),
    load = TRUE,
    overwrite = TRUE,
    show = FALSE
  )

  cat("\nPlugin 'rk.network.graphs' generado con éxito.\n")
})
