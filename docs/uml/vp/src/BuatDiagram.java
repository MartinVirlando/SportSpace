import com.vp.plugin.*;
import com.vp.plugin.diagram.*;
import com.vp.plugin.diagram.connector.*;
import com.vp.plugin.diagram.shape.*;
import com.vp.plugin.model.*;
import com.vp.plugin.model.factory.*;
import java.awt.*;
import java.awt.font.FontRenderContext;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.List;

/**
 * Plugin Visual Paradigm yang membuat diagram UML Sport Space dari data/*.tsv.
 * Dijalankan lewat baris perintah (jalankan.sh). Argumennya satu: berkas pengaturan berisi
 * data=..., keluar=..., proyek=..., skala=..., daftar=nama1,nama2
 */
public class BuatDiagram implements VPPlugin, VPPluginCommandLineSupport {
  private DiagramManager dm;
  private IModelElementFactory f;
  private final Map<String, IClass> kelas = new HashMap<>();   // dipakai bersama Class (a), (b), dan Sequence
  private final Map<String, IActor> aktor = new HashMap<>();
  private PrintWriter laporan;

  public void loaded(VPPluginInfo info) {}
  public void unloaded() {}

  public void invoke(String[] args) {
    try { jalan(args[0]); } catch (Throwable t) { galat("SEMUA", t); }
  }

  private void galat(String apa, Throwable t) {
    System.out.println("GAGAL " + apa + ": " + t);
    StackTraceElement[] s = t.getStackTrace();
    for (int i = 0; i < Math.min(8, s.length); i++) System.out.println("   " + s[i]);
  }

  private void jalan(String berkasAtur) throws Exception {
    Properties atur = new Properties();
    try (Reader r = Files.newBufferedReader(Paths.get(berkasAtur), StandardCharsets.UTF_8)) { atur.load(r); }
    ProjectManager pm = ApplicationManager.instance().getProjectManager();
    dm = ApplicationManager.instance().getDiagramManager();
    f = IModelElementFactory.instance();
    kosongkan(pm.getProject());
    File keluar = new File(atur.getProperty("keluar"));
    laporan = new PrintWriter(new OutputStreamWriter(new FileOutputStream(new File(keluar, "laporan.tsv")), StandardCharsets.UTF_8));
    List<IDiagramUIModel> semua = new ArrayList<>();
    for (String nama : atur.getProperty("daftar").split(",")) {
      try {
        IDiagramUIModel d = buat(Paths.get(atur.getProperty("data"), nama + ".tsv"));
        semua.add(d);
        ekspor(d, new File(keluar, nama + ".png"), Float.parseFloat(atur.getProperty("skala", "2")));
        lapor(nama, d);
        System.out.println("SELESAI " + nama);
      } catch (Throwable t) { galat(nama, t); }
    }
    laporan.close();
    System.out.println("Simpan proyek: " + pm.saveProjectAs(new File(atur.getProperty("proyek"))));
  }

  /** Mengosongkan salinan proyek dasar, karena newProject() menunggu dialog. */
  private void kosongkan(IProject p) {
    for (IDiagramUIModel d : p.toDiagramArray()) d.delete();
    for (String jenis : new String[]{"Actor", "UseCase", "System", "Association", "Include", "Extend", "Generalization", "Class", "Model", "Package"})
      for (IModelElement m : p.toAllLevelModelElementArray(jenis)) { try { m.delete(); } catch (RuntimeException sudahTerhapus) { /* ikut terhapus bersama induknya */ } }
  }

  private void ekspor(IDiagramUIModel d, File berkas, float skala) {
    ExportDiagramAsImageOption o = new ExportDiagramAsImageOption(ExportDiagramAsImageOption.IMAGE_TYPE_PNG);
    o.setScale(skala); o.setTextAntiAliasing(true); o.setGraphicAntiAliasing(true);
    ApplicationManager.instance().getModelConvertionManager().exportDiagramAsImage(d, berkas, o);
  }

  // ---------- Membaca data ----------
  private static class Baris extends HashMap<String, String> {
    String macam;
    int i(String k) { return Integer.parseInt(get(k)); }
    boolean ada(String k) { return containsKey(k); }
  }

  private List<Baris> baca(Path p) throws IOException {
    List<Baris> hasil = new ArrayList<>();
    for (String l : Files.readAllLines(p, StandardCharsets.UTF_8)) {
      if (l.isEmpty()) continue;
      String[] k = l.split("\t"); Baris b = new Baris(); b.macam = k[0];
      for (int i = 1; i < k.length; i++) { int s = k[i].indexOf('='); b.put(k[i].substring(0, s), k[i].substring(s + 1).replace("\\n", "\n").replace("\\\\", "\\")); }
      hasil.add(b);
    }
    return hasil;
  }

  private static Point[] titik(Baris b) {
    String[] s = b.get("titik").split(";"); Point[] p = new Point[s.length];
    for (int i = 0; i < s.length; i++) { String[] q = s[i].split(","); p[i] = new Point(Integer.parseInt(q[0]), Integer.parseInt(q[1])); }
    return p;
  }

  // ---------- Gaya: hitam-putih, Arial 11, garis hitam tipis ----------
  private int huruf = 11;   // Class diagram memakai huruf lebih besar supaya kotak kelas terisi seperti gambar acuan
  private static final FontRenderContext FRC = new FontRenderContext(null, true, true);
  private static int lebarTeks(String s, int gaya, int ukuran) { double w = 0; for (String l : s.split("\n")) w = Math.max(w, new Font("Arial", gaya, ukuran).getStringBounds(l, FRC).getWidth()); return (int) Math.ceil(w); }

  private <T extends IDiagramElement> T gaya(T u) {
    u.getElementFont().setValues("Arial", false, false, huruf, Color.BLACK);
    u.getLineModel().setColor(Color.BLACK);
    if (u instanceof IShapeUIModel) { ((IShapeUIModel) u).getFillColor().setType(1); ((IShapeUIModel) u).getFillColor().setColor1(Color.WHITE); }
    return u;
  }

  private IShapeUIModel bentuk(IDiagramUIModel d, IModelElement m, int x, int y, int w, int h) {
    IShapeUIModel u = (IShapeUIModel) dm.createDiagramElement(d, m);
    u.setBounds(x, y, w, h); gaya(u); u.setRequestResetCaption(true); return u;
  }

  private IConnectorUIModel garis(IDiagramUIModel d, IModelElement m, IDiagramElement a, IDiagramElement b, Point[] p, boolean lengkung) {
    IConnectorUIModel c = (IConnectorUIModel) dm.createConnector(d, m, a, b, p);
    gaya(c); c.setConnectorStyle(lengkung ? IConnectorUIModel.CS_CURVE : IConnectorUIModel.CS_OBLIQUE); c.setRequestResetCaption(true); return c;
  }

  /** Meletakkan label garis dengan titik tengah tertentu. */
  private void label(IConnectorUIModel c, String teks, int cx, int cy) {
    c.resetCaption(); ICaptionUIModel k = c.getCaptionUIModel(); int w = lebarTeks(teks, Font.PLAIN, huruf) + 22, h = (huruf + 2) * teks.split("\n").length;
    k.setSide(ICaptionUIModel.SIDE_FREEMOVE); k.setBounds(cx - w / 2, cy - h / 2, w, h); c.setRequestResetCaption(false);
  }
  private void label(IConnectorUIModel c, String teks, String posisi) { if (posisi == null) return; String[] q = posisi.split(","); label(c, teks, Integer.parseInt(q[0]), Integer.parseInt(q[1])); }

  private IShapeUIModel catatan(IDiagramUIModel d, Baris b, boolean rataTengah) {
    INOTE n = f.createNOTE(); n.setName(b.get("id"));
    String isi = b.get("nama").replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\n", "<br>");
    n.setHTMLDescription("<html><head><style type=\"text/css\">p { margin: 0" + (rataTengah ? "" : "; margin-right: 12px") + " } body { font-family: " + (rataTengah ? "Tahoma; font-size: 11" : "Arial; font-size: 12") + "px; color: #000000 }</style></head><body><p" + (rataTengah ? " align=\"center\"" : "") + ">" + isi + "</p></body></html>");
    return bentuk(d, n, b.i("x"), b.i("y"), b.i("w") + (rataTengah ? 8 : 0), b.i("h"));
  }

  // ---------- Membuat satu diagram ----------
  private Map<String, IDiagramElement> elemen;
  private Map<String, IModelElement> model;

  private IDiagramUIModel buat(Path berkas) throws Exception {
    List<Baris> isi = baca(berkas); Baris kepala = isi.get(0); String jenis = kepala.get("jenis");
    elemen = new HashMap<>(); model = new HashMap<>(); huruf = jenis.equals("ClassDiagram") ? 12 : 11;
    IDiagramUIModel d = dm.createDiagram(jenis); d.setName(kepala.get("nama"));
    d.setAlignToGrid(false); d.setAutoFitShapesSize(false); d.setConnectorLineJumps(IConnectorUIModel.CLJ_OFF); d.setDiagramBackground(Color.WHITE);
    IModel wadah = f.createModel(); wadah.setName(kepala.get("nama"));
    switch (jenis) {
      case "ActivityDiagram": activity(d, isi, wadah); break;
      case "UseCaseDiagram": useCase(d, isi); break;
      case "ClassDiagram": kelas(d, isi); break;
      case "InteractionDiagram": sequence((IInteractionDiagramUIModel) d, isi); break;
      default: erd(d, isi, wadah);
    }
    if (wadah.childCount() == 0) wadah.delete();
    return d;
  }

  // ---------- Activity ----------
  private void activity(IDiagramUIModel d, List<Baris> isi, IModel wadah) {
    ((IActivityDiagramUIModel) d).setDecisionMergeNodeConnectionPointStyle(IActivityDiagramUIModel.DECISION_MERGE_NODE_CONNECTION_POINT_STYLE_DEFAULT);
    List<IShapeUIModel> lajur = new ArrayList<>(); List<IActivityPartition> bagian = new ArrayList<>(); final int judul = 28;
    for (Baris b : isi) if (b.macam.equals("lajur")) {
      IActivitySwimlane2 sw = f.createActivitySwimlane2(); wadah.addChild(sw);
      IActivitySwimlane2NewUIModel us = (IActivitySwimlane2NewUIModel) dm.createDiagramElement(d, sw); us.setBounds(b.i("x"), b.i("y"), b.i("w"), b.i("h"));
      String[] kolom = b.get("kolom").split(";"); String[] idJudul = new String[kolom.length], idKolom = new String[kolom.length];
      for (int k = 0; k < kolom.length; k++) {
        String[] q = kolom[k].split("\\|"); int x = Integer.parseInt(q[1]), w = Integer.parseInt(q[2]) - x;
        IActivityPartition p = f.createActivityPartition(); sw.addVerticalPartition(p); p.setName(q[0]); bagian.add(p);
        IShapeUIModel h = (IShapeUIModel) dm.createDiagramElement(d, p); h.setBounds(x, b.i("y"), w, judul); gaya(h).getElementFont().setSize(14); h.getLineModel().setWeight(1f); us.addChild(h); h.setRequestResetCaption(true);
        IActivitySwimlane2CompartmentUIModel c = (IActivitySwimlane2CompartmentUIModel) dm.createDiagramElement(d, IShapeTypeConstants.SHAPE_TYPE_ACTIVITY_SWIMLANE2_COMPARTMENT);
        c.setVerticalPartitionId(h.getId()); c.setBounds(x, b.i("y") + judul, w, b.i("h") - judul); gaya(c).getLineModel().setWeight(1f); us.addChild(c);
        idJudul[k] = h.getId(); idKolom[k] = c.getId(); lajur.add(c);
      }
      us.setVerticalPartitionIds(idJudul); us.setCompartmentIds(idKolom);
    }
    for (Baris b : isi) if (b.macam.equals("bentuk")) {
      IModelElement m; int x = b.i("x"), y = b.i("y"), w = b.i("w"), h = b.i("h"); IShapeUIModel u;
      if (b.get("jenis").equals("catatan")) { u = catatan(d, b, true); m = u.getModelElement(); }
      else {
        switch (b.get("jenis")) {
          case "awal": m = f.createInitialNode(); break;
          case "akhir": m = f.createActivityFinalNode(); break;
          case "decision": m = f.createDecisionNode(); break;
          case "merge": m = f.createMergeNode(); break;
          default: m = f.createActivityAction();
        }
        wadah.addChild(m); m.setName(b.getOrDefault("nama", ""));
        boolean ketupat = b.get("jenis").equals("decision") || b.get("jenis").equals("merge");
        u = ketupat ? bentuk(d, m, x - 3, y - 7, w + 6, h + 14) : bentuk(d, m, x, y, w, h);   // VP menggambar belah ketupat lebih kecil dari bingkainya
        if (ketupat) u.setConnectionPointType(IShapeUIModel.CONNECTION_POINT_TYPE_ROUNDTHESHAPE);   // garis boleh menempel di sisi, tidak ditarik ke sudut
        if (b.get("jenis").equals("awal") || b.get("jenis").equals("akhir")) u.getFillColor().setColor1(Color.BLACK);
      }
      lajur.get(b.i("lajur")).addChild(u); elemen.put(b.get("id"), u); model.put(b.get("id"), m);
    }
    for (Baris b : isi) if (b.macam.equals("garis")) {
      if (b.get("jenis").equals("jangkar")) { jangkar(d, b); continue; }
      IControlFlow c = f.createControlFlow(); c.setFrom(model.get(b.get("dari"))); c.setTo(model.get(b.get("ke"))); if (b.ada("guard")) c.setGuard(b.get("guard"));
      IConnectorUIModel u = garis(d, c, elemen.get(b.get("dari")), elemen.get(b.get("ke")), titik(b), false);
      if (b.ada("guard")) label(u, "[" + b.get("guard") + "]", b.get("label"));
    }
  }

  private void jangkar(IDiagramUIModel d, Baris b) {
    IAnchor a = f.createAnchor(); a.setFrom(model.get(b.get("dari"))); a.setTo(model.get(b.get("ke")));
    garis(d, a, elemen.get(b.get("dari")), elemen.get(b.get("ke")), titik(b), false);
  }

  // ---------- Use Case ----------
  private void useCase(IDiagramUIModel d, List<Baris> isi) {
    IUseCaseDiagramUIModel du = (IUseCaseDiagramUIModel) d; du.setShowUseCaseExtensionPoint(true); du.setShowExtendCondition(false);
    ISystem sistem = null; IShapeUIModel us = null; Map<String, IExtensionPoint> ekstensi = new HashMap<>();
    for (Baris b : isi) if (b.macam.equals("bentuk")) {
      IModelElement m; int x = b.i("x"), y = b.i("y"), w = b.i("w"), h = b.i("h"); IShapeUIModel u;
      switch (b.get("jenis")) {
        case "sistem": sistem = f.createSystem(); m = sistem; m.setName(b.get("nama")); u = us = bentuk(d, m, x, y, w, h); u.getElementFont().setBold(true); break;
        case "aktor": IActor a = f.createActor(); a.setName(b.get("nama")); aktor.put(b.get("nama"), a); m = a; u = bentuk(d, m, x, y, w, h); break;
        case "catatan": u = catatan(d, b, false); m = u.getModelElement(); us.addChild(u); break;
        default: IUseCase c = f.createUseCase(); sistem.addChild(c); c.setName(b.get("nama")); m = c;
          if (b.ada("ekstensi")) for (String e : b.get("ekstensi").split(";")) { IExtensionPoint ep = f.createExtensionPoint(); ep.setName(e); c.addChild(ep); ekstensi.put(e, ep); }
          u = bentuk(d, m, x, y, w, h); us.addChild(u); if (b.ada("ekstensi")) ((IUseCaseUIModel) u).setShowExtensionPoint(true);
      }
      elemen.put(b.get("id"), u); model.put(b.get("id"), m);
    }
    for (Baris b : isi) if (b.macam.equals("garis")) {
      IModelElement a = model.get(b.get("dari")), c = model.get(b.get("ke")); IRelationship r; String teks = null;
      switch (b.get("jenis")) {
        case "generalisasi": IGeneralization g = f.createGeneralization(); g.setFrom(a); g.setTo(c); r = g; break;
        case "include": IInclude in = f.createInclude(); in.setFrom(a); in.setTo(c); stereotipKecil(in, "include"); r = in; teks = "<<include>>"; break;
        case "extend": IExtend ex = f.createExtend(); ex.setFrom(a); ex.setTo(c); ex.setExtensionPoint(ekstensi.get(b.get("titikEkstensi"))); if (b.ada("syarat")) ex.setCondition(b.get("syarat")); stereotipKecil(ex, "extend"); r = ex; teks = "<<extend>>"; break;
        default: IAssociation as = f.createAssociation(); as.setFrom(a); as.setTo(c); netral(as); r = as;
      }
      IConnectorUIModel u = garis(d, r, elemen.get(b.get("dari")), elemen.get(b.get("ke")), titik(b), "1".equals(b.get("lengkung")));
      if (teks != null) label(u, teks, b.get("label"));
      if (b.ada("id")) { elemen.put(b.get("id"), u); model.put(b.get("id"), r); }
    }
  }

  /** Stereotip bawaan VP tertulis "Include"/"Extend"; UML menulisnya huruf kecil. */
  private void stereotipKecil(IModelElement m, String kecil) { for (IStereotype s : m.toStereotypeModelArray()) m.removeStereotype(s); m.addStereotype(kecil); }
  private void netral(IAssociation a) { ((IAssociationEnd) a.getFromEnd()).setNavigable(IAssociationEnd.NAVIGABLE_UNSPECIFIED); ((IAssociationEnd) a.getToEnd()).setNavigable(IAssociationEnd.NAVIGABLE_UNSPECIFIED); }

  // ---------- Class ----------
  private void kelas(IDiagramUIModel d, List<Baris> isi) {
    IClassDiagramUIModel dk = (IClassDiagramUIModel) d; dk.setShowClassEmptyCompartments(IClassDiagramUIModel.SHOW_CLASS_EMPTY_COMPARTMENTS_NO); dk.setShowEllipsisForUnshownClassMembers(IClassDiagramUIModel.SHOW_ELLIPSIS_FOR_UNSHOWN_CLASS_MEMBERS_NO); dk.setClassFitSizeWhenShowHideMember(false); dk.setSuppressImplied1MultiplicityForAttributeAndAssociationEnd(false);
    Set<String> baru = new HashSet<>(); Map<String, Integer> lebar = new HashMap<>();   // lebar teks anggota terpanjang tiap kelas (VP menulis "nama : Tipe")
    for (Baris b : isi) if (b.macam.equals("anggota")) lebar.merge(b.get("kelas"), lebarTeks(b.get("isi").replace(": ", " : ").replaceFirst(" ", ""), Font.PLAIN, 13) + 12, Math::max);
    for (Baris b : isi) if (b.macam.equals("bentuk") && b.get("jenis").equals("kelas") && !kelas.containsKey(b.get("nama"))) { IClass c = f.createClass(); c.setName(b.get("nama")); if (b.ada("stereotip")) c.addStereotype(b.get("stereotip")); kelas.put(b.get("nama"), c); baru.add(b.get("nama")); }
    for (Baris b : isi) if (b.macam.equals("anggota") && baru.contains(b.get("kelas"))) anggota(kelas.get(b.get("kelas")), b.get("isi"));
    for (Baris b : isi) if (b.macam.equals("bentuk")) {
      IShapeUIModel u;
      if (b.get("jenis").equals("catatan")) { u = catatan(d, b, false); model.put(b.get("id"), u.getModelElement()); }
      else {
        IClass c = kelas.get(b.get("nama")); u = bentuk(d, c, b.i("x"), b.i("y"), Math.max(b.i("w"), lebar.getOrDefault(b.get("nama"), 0)), b.i("h")); u.getElementFont().setSize(13); IClassUIModel k = (IClassUIModel) u; k.setShowEmptyCompartments(2); k.setShowEllipsisForUnshownMembers(2); k.setWrapMembers(false); k.setAttributeSortType(IClassUIModel.SORT_TYPE_NO_SORTING); k.setOperationSortType(IClassUIModel.SORT_TYPE_NO_SORTING);
        if (b.ada("ringkas")) { k.setShowAttributeType(IClassUIModel.ATTR_SHOW_TYPE_NONE); k.setShowOperationType(IClassUIModel.OP_SHOW_TYPE_NONE); }
        model.put(b.get("id"), c);
      }
      elemen.put(b.get("id"), u);
    }
    for (Baris b : isi) if (b.macam.equals("garis")) {
      IModelElement a = model.get(b.get("dari")), c = model.get(b.get("ke")); IRelationship r; String jenis = b.get("jenis"); boolean lengkung = "1".equals(b.get("lengkung"));
      if (jenis.equals("jangkar")) { jangkar(d, b); continue; }
      if (jenis.equals("generalisasi")) { IGeneralization g = f.createGeneralization(); g.setFrom(a); g.setTo(c); garis(d, g, elemen.get(b.get("dari")), elemen.get(b.get("ke")), titik(b), lengkung); continue; }
      if (jenis.equals("dependensi")) { IDependency p = f.createDependency(); p.setFrom(a); p.setTo(c); p.addStereotype(b.get("stereotip")); IConnectorUIModel u = garis(d, p, elemen.get(b.get("dari")), elemen.get(b.get("ke")), titik(b), lengkung); label(u, "<<" + b.get("stereotip") + ">>", b.get("label")); continue; }
      IAssociation as = f.createAssociation(); if (b.ada("nama")) as.setName(b.get("nama")); as.setFrom(a); as.setTo(c); netral(as); as.setDirection(IAssociation.DIRECTION_FROM_TO);
      IAssociationEnd ea = (IAssociationEnd) as.getFromEnd(), ec = (IAssociationEnd) as.getToEnd(); ea.setMultiplicity(b.get("mulA")); ec.setMultiplicity(b.get("mulB"));
      if (jenis.equals("komposisi")) ea.setAggregationKind(IAssociationEnd.AGGREGATION_KIND_COMPOSITED); if (jenis.equals("asosiasiArah")) ec.setNavigable(IAssociationEnd.NAVIGABLE_NAVIGABLE);
      IAssociationUIModel u = (IAssociationUIModel) garis(d, as, elemen.get(b.get("dari")), elemen.get(b.get("ke")), titik(b), lengkung);
      u.setShowDirection(b.ada("nama")); u.setPaintThroughLabel(0); if (b.ada("nama")) label(u, "    " + b.get("nama"), b.get("label")); else { u.resetCaption(); u.setRequestResetCaption(false); } // tanpa ini VP mengembalikan multiplisitas ke letak bawaannya
      u.setHasMultiplicityAShape(true); u.setHasMultiplicityBShape(true); u.setMultiplicityARectangle(kotak(b.get("mulA"), b.get("labelA"))); u.setMultiplicityBRectangle(kotak(b.get("mulB"), b.get("labelB")));
    }
  }
  private Rectangle kotak(String teks, String posisi) { String[] q = posisi.split(","); int w = lebarTeks(teks, Font.PLAIN, huruf) + 6; return new Rectangle(Integer.parseInt(q[0]) - w / 2, Integer.parseInt(q[1]) - 7, w, 14); }

  /** Contoh isi: "+ salinDenganJarak(jarak: double): LapanganModel" atau "- _db: FirebaseFirestore". */
  private void anggota(IClass c, String s) {
    String vis = s.charAt(0) == '-' ? "private" : "public"; s = s.substring(1).trim(); int kurung = s.indexOf('('); int titikDua = s.indexOf(':');
    if (kurung < 0 || (titikDua >= 0 && titikDua < kurung)) { IAttribute a = f.createAttribute(); a.setName(s.substring(0, titikDua).trim()); a.setType(s.substring(titikDua + 1).trim()); a.setVisibility(vis); c.addAttribute(a); return; }
    int tutup = s.lastIndexOf("): "); IOperation o = f.createOperation(); o.setName(s.substring(0, kurung)); o.setVisibility(vis); o.setReturnType(s.substring(tutup + 3).trim());
    String par = s.substring(kurung + 1, tutup); int dalam = 0, mulai = 0;
    for (int i = 0; i <= par.length(); i++) { char k = i < par.length() ? par.charAt(i) : ','; if (k == '<') dalam++; else if (k == '>') dalam--; else if (k == ',' && dalam == 0) { String q = par.substring(mulai, i).trim(); mulai = i + 1; if (q.isEmpty()) continue; int t = q.indexOf(':'); IParameter p = f.createParameter(); p.setName(q.substring(0, t).trim()); p.setType(q.substring(t + 1).trim()); o.addParameter(p); } }
    c.addOperation(o);
  }

  // ---------- Sequence ----------
  private void sequence(IInteractionDiagramUIModel d, List<Baris> isi) {
    d.setSequenceNumberHandling(IInteractionDiagramUIModel.MANUAL); d.setSequenceNumbering(IInteractionDiagramUIModel.SINGLE_LEVEL); d.setShowSequenceNumbers(true); d.setShowActivations(false); d.setAutoExtendActivations(false);
    IFrame bingkai = d.getRootFrame(true); Map<String, Integer> pusat = new HashMap<>(), kiri = new HashMap<>(); Map<String, IInteractionOperand> operan = new HashMap<>(); List<IShapeUIModel> depan = new ArrayList<>();
    // Objek dulu, supaya fragmen dan pesan berada di atasnya
    for (Baris b : isi) if (b.macam.equals("bentuk")) {
      String id = b.get("id");
      if (b.get("jenis").equals("aktorSeq")) { IInteractionActor a = f.createInteractionActor(); bingkai.addChild(a); a.setName(b.get("nama")); IActor ac = aktor.get(b.get("nama").startsWith("Mitra") ? "Mitra" : "Pengguna"); if (ac != null) a.setReferencedActor(ac); IShapeUIModel u = bentuk(d, a, b.i("cx") - 15, b.i("y"), 30, b.i("h")); elemen.put(id, u); model.put(id, a); pusat.put(id, b.i("cx")); }
      else if (b.get("jenis").equals("lifeline")) { IInteractionLifeLine l = f.createInteractionLifeLine(); bingkai.addChild(l); l.setName(b.get("nama")); IClass k = kelas.get(b.get("kelas")); if (k != null) l.setBaseClassifier(k); else System.out.println("  kelas " + b.get("kelas") + " belum ada"); IInteractionLifeLineUIModel u = (IInteractionLifeLineUIModel) bentuk(d, l, b.i("cx") - b.i("w") / 2, b.i("y"), b.i("w"), b.i("h")); u.setShowClassifier(false); elemen.put(id, u); model.put(id, l); pusat.put(id, b.i("cx")); kiri.put(id, b.i("cx") - b.i("w") / 2); }
    }
    for (Baris b : isi) if (b.macam.equals("bentuk") && b.get("jenis").equals("fragmen")) {
      ICombinedFragment cf = f.createCombinedFragment(); bingkai.addChild(cf); cf.setInteractionOperator(b.get("op"));
      for (Map.Entry<String, Integer> e : pusat.entrySet()) if (e.getValue() > b.i("x") && e.getValue() < b.i("x") + b.i("w")) cf.addCoveredLifeLine(model.get(e.getKey()));
      IShapeUIModel u = bentuk(d, cf, b.i("x"), b.i("y"), b.i("w"), b.i("h")); String[] bag = b.get("bagian").split(";"); int bawah = b.i("y") + b.i("h");
      for (int k = 0; k < bag.length; k++) { String[] q = bag[k].split("\\|"); int y = Integer.parseInt(q[1]), y2 = k + 1 < bag.length ? Integer.parseInt(bag[k + 1].split("\\|")[1]) : bawah; IInteractionOperand o = f.createInteractionOperand(); cf.addOperand(o); IInteractionConstraint c = f.createInteractionConstraint(); c.setConstraint(q[0]); o.setGuard(c); int atas = k == 0 ? y + 16 : y; IShapeUIModel uo = bentuk(d, o, b.i("x"), atas, b.i("w"), y2 - atas); u.addChild(uo); operan.put(b.get("id") + ":" + k, o); }
      u.setBounds(b.i("x"), b.i("y"), b.i("w"), b.i("h")); elemen.put(b.get("id"), u); model.put(b.get("id"), cf);
    }
    for (Baris b : isi) {
      if (b.macam.equals("bentuk") && b.get("jenis").equals("catatan")) { elemen.put(b.get("id"), catatan(d, b, false)); }
      if (b.macam.equals("bentuk") && b.get("jenis").equals("pemisah")) {
        String[] q = b.get("kotak").split(","); int k1 = Integer.parseInt(q[0]), k2 = k1 + Integer.parseInt(q[2]);   // garis dipotong di kiri dan kanan judul
        for (int[] g : new int[][]{{b.i("x"), k1}, {k2, b.i("x") + b.i("w")}}) { IRectangle s = f.createRectangle(); s.setName(" "); bentuk(d, s, g[0], b.i("y"), g[1] - g[0], b.i("h")); }
        IRectangle k = f.createRectangle(); k.setName(b.get("nama")); IShapeUIModel u = bentuk(d, k, Integer.parseInt(q[0]), Integer.parseInt(q[1]), Integer.parseInt(q[2]), Integer.parseInt(q[3])); u.getElementFont().setBold(true); u.getLineModel().setWeight(1.5f); depan.add(u);
      }
      if (!b.macam.equals("garis")) continue;
      String a = b.get("dari"), c = b.get("ke"), tipe = b.get("tipe"); int y = b.i("y"), xa = pusat.get(a), xc = pusat.get(c);
      IMessage m = f.createMessage(); m.setName(b.get("nama")); m.setFrom(model.get(a)); m.setTo(model.get(c)); m.setSequenceNumber(b.get("no")); Point[] p = {new Point(xa, y), new Point(xc, y)};
      if (tipe.equals("balik")) m.setActionType(f.createActionTypeReturn());
      if (tipe.equals("diri")) { m.setType(IMessage.TYPE_SELF_MESSAGE); int sx = b.i("sx"); p = new Point[]{new Point(xa, y), new Point(sx, y), new Point(sx, b.i("y2")), new Point(xa, b.i("y2"))}; }
      if (tipe.equals("buat")) { m.setType(IMessage.TYPE_CREATE_MESSAGE); m.addStereotype("create"); p[1].x = kiri.get(c); }
      IConnectorUIModel u = garis(d, m, elemen.get(a), elemen.get(c), p, false); String teks = b.get("no") + ": " + b.get("nama");
      int lebar = lebarTeks(teks, Font.PLAIN, huruf); if (tipe.equals("diri")) label(u, teks, xa + 8 + lebar / 2 + 11, y - 8); else if (!tipe.equals("buat")) label(u, teks, Math.min(xa, xc) + 14 + lebar / 2 + (xa > xc ? 6 : model.get(a) instanceof IInteractionActor ? 3 : 0), y - 8);
      if (b.ada("grup")) operan.get(b.get("grup")).addMessage(m);
      elemen.put(b.get("id"), u); model.put(b.get("id"), m);
    }
    for (IShapeUIModel u : depan) u.bringToFront();
  }

  // ---------- ERD (notasi Chen) ----------
  private void erd(IDiagramUIModel d, List<Baris> isi, IModel wadah) {
    Map<String, IModel> induk = new HashMap<>();
    for (Baris b : isi) if (b.macam.equals("bentuk")) {
      IModelElement m;
      switch (b.get("jenis")) {
        case "entitas": m = f.createChenERDEntity(); break;
        case "entitasLemah": m = f.createChenERDWeakEntity(); break;
        case "relasi": m = f.createChenERDRelationship(); break;
        case "relasiLemah": m = f.createChenERDWeakRelationship(); break;
        case "kunci": m = f.createChenERDKeyAttribute(); break;
        case "kunciParsial": m = f.createChenERDPartialKeyAttribute(); break;
        case "multivalued": m = f.createChenERDMultivaluedAttribute(); break;
        case "derived": m = f.createChenERDDerivedAttribute(); break;
        default: throw new IllegalArgumentException(b.get("jenis"));
      }
      IModel w = wadah; if (b.ada("induk")) { w = induk.get(b.get("induk")); if (w == null) { w = f.createModel(); w.setName(b.get("induk")); wadah.addChild(w); induk.put(b.get("induk"), w); } }
      w.addChild(m); m.setName(b.get("nama")); IShapeUIModel u = bentuk(d, m, b.i("x"), b.i("y"), b.i("w"), b.i("h")); elemen.put(b.get("id"), u); model.put(b.get("id"), m);
    }
    for (Baris b : isi) if (b.macam.equals("garis")) {
      IModelElement a = model.get(b.get("dari")), c = model.get(b.get("ke")); IRelationship r; int kard = "1".equals(b.get("kardinal")) ? 2 : "N".equals(b.get("kardinal")) ? 3 : 4;
      switch (b.get("jenis")) {
        case "garisAtribut": IChenERDAttributeLink l = f.createChenERDAttributeLink(); l.setFrom(a); l.setTo(c); r = l; break;
        case "total": IChenERDTotalParticipation t = f.createChenERDTotalParticipation(); t.setFrom(a); t.setTo(c); t.setCardinality(kard); r = t; break;
        case "parsial": IChenERDOptionalParticipation o = f.createChenERDOptionalParticipation(); o.setFrom(a); o.setTo(c); o.setCardinality(kard); r = o; break;
        // VP menolak garis tunggal bawaan pada relasi lemah, jadi sisi pemilik memakai konektor umum
        default: IGenericConnector g = f.createGenericConnector(); g.setFrom(a); g.setTo(c); g.setName(b.get("kardinal")); r = g;
      }
      IConnectorUIModel u = garis(d, r, elemen.get(b.get("dari")), elemen.get(b.get("ke")), titik(b), "1".equals(b.get("lengkung")));
      if (b.ada("label")) label(u, b.get("kardinal"), b.get("label"));
    }
  }

  // ---------- Laporan isi diagram yang benar-benar tersimpan, untuk dicocokkan periksa.js ----------
  private static String bersih(String s) { return s == null ? "" : s.replace("\t", " ").replace("\r", "").replace("\n", "\\n"); }
  private void lapor(String nama, IDiagramUIModel d) {
    Iterator it = d.diagramElementIterator();
    while (it.hasNext()) {
      IDiagramElement u = (IDiagramElement) it.next(); IModelElement m = u.getModelElement(); String jenis = u.getShapeType(), isi = m == null ? "" : bersih(m.getName());
      if (m instanceof INOTE) isi = bersih(((INOTE) m).getHTMLDescription().replaceAll("(?s)<head>.*?</head>", "").replaceAll("<[^>]*>", " ").replace("&lt;", "<").replace("&gt;", ">").replace("&#8730;", "√").replace("&#183;", "·").replace("&#8722;", "−").replace("&quot;", "\"").replace("&amp;", "&"));
      if (u instanceof IConnectorUIModel) {
        IConnectorUIModel c = (IConnectorUIModel) u; String lain = "";
        if (m instanceof IControlFlow) lain = bersih(((IControlFlow) m).getGuard());
        if (m instanceof IAssociation) { IAssociationEnd a = (IAssociationEnd) ((IAssociation) m).getFromEnd(), b = (IAssociationEnd) ((IAssociation) m).getToEnd(); lain = a.getMultiplicity() + "|" + b.getMultiplicity() + "|" + a.getAggregationKind() + "|" + b.getNavigable(); }
        if (m instanceof IChenERDTotalParticipation) lain = "" + ((IChenERDTotalParticipation) m).getCardinality(); if (m instanceof IChenERDOptionalParticipation) lain = "" + ((IChenERDOptionalParticipation) m).getCardinality();
        if (m instanceof IMessage) lain = ((IMessage) m).getSequenceNumber() + "|" + ((IMessage) m).getType() + "|" + (((IMessage) m).getActionType() == null ? "" : ((IMessage) m).getActionType().getModelType());
        StringBuilder st = new StringBuilder(); if (m != null) { IStereotype[] daftar = m.toStereotypeModelArray(); if (daftar != null) for (IStereotype s : daftar) st.append(s.getName()); }
        laporan.println(nama + "\tgaris\t" + jenis + "\t" + isi + "\t" + namaUjung(c.getFromShape()) + "\t" + namaUjung(c.getToShape()) + "\t" + lain + "\t" + st);
      } else {
        StringBuilder ang = new StringBuilder(); if (m instanceof IClass) { IClass k = (IClass) m; for (IAttribute a : k.toAttributeArray()) ang.append(tanda(a.getVisibility()) + a.getName() + ": " + a.getTypeAsString() + "~"); for (IOperation o : k.toOperationArray()) { ang.append(tanda(o.getVisibility()) + o.getName() + "("); int n = 0; for (IParameter p : o.toParameterArray()) ang.append((n++ > 0 ? ", " : "") + p.getName() + ": " + p.getTypeAsString()); ang.append("): " + o.getReturnTypeAsString() + "~"); } }
        if (m instanceof IInteractionOperand) isi = bersih(((IInteractionOperand) m).getGuard().getConstraint()); if (m instanceof ICombinedFragment) isi = ((ICombinedFragment) m).getInteractionOperator();
        laporan.println(nama + "\tbentuk\t" + jenis + "\t" + isi + "\t" + u.getX() + "," + u.getY() + "," + u.getWidth() + "," + u.getHeight() + "\t" + ang);
      }
    }
  }
  private static String tanda(String v) { return "private".equals(v) ? "- " : "+ "; }
  private static String namaUjung(IShapeUIModel u) { return u == null ? "?" : u.getShapeType() + ":" + bersih(u.getModelElement() == null ? "" : u.getModelElement().getName()) + "@" + u.getX() + "," + u.getY(); }
}
