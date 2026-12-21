# Gambar 3.4 Use Case Diagram Sport Space -> XML Visual Paradigm (struktur "Simple").
# Impor di VP: Project > Import > XML, Matching By Internal ID, "Generate new ID" TIDAK dicentang,
# "Import project properties" TIDAK dicentang. Impor ulang memperbarui diagram yang sama.
# Sumber isi: docs/uml/3.4-use-case.puml dan docs/SPESIFIKASI-UML.md bagian 1.
# Format Actor/UseCase/Association disalin dari ekspor asli VP (docs/uml/uji-xml/simple).
# Format System/Include/Extend/Generalization ditebak lalu diuji 8 Des: Include dan Generalization benar,
# arah Extend dibalik (lihat komentar di bawah), System perlu FillColor putih. Label stereotip masih diuji.
# Urutan pembuatan ID jangan diubah: ID berurutan, dan impor ulang mencocokkan lewat ID.
param([string]$Out = "$PSScriptRoot\..\vp-xml\3.4-use-case.xml")

$script:n = 0
function New-Id { $script:n++; return ('SSuc{0:D12}' -f $script:n) }
function Esc([string]$s) { return [System.Security.SecurityElement]::Escape($s) }

$models = New-Object System.Text.StringBuilder
$assocModels = New-Object System.Text.StringBuilder
$relModels = @{ Include = (New-Object System.Text.StringBuilder); Extend = (New-Object System.Text.StringBuilder); Generalization = (New-Object System.Text.StringBuilder) }
$shapes = New-Object System.Text.StringBuilder
$conns = New-Object System.Text.StringBuilder
$script:z = 1
$el = @{}
# Stereotip «include»/«extend»: label panah di VP berasal dari stereotip yang ditempel ke relasi
$stereo = @{ Include = @{ Id = 'SSucSTInclude001'; Name = 'include' }; Extend = @{ Id = 'SSucSTExtend0001'; Name = 'extend' } }

function Add-Connector($tag, $c, $m, $a, $b, $x1, $y1, $x2, $y2, $capW = 20, $capH = 0) {
  $bx = [Math]::Min($x1,$x2) - 50; $by = [Math]::Min($y1,$y2) - 50
  $bw = [Math]::Abs($x2-$x1) + 100; $bh = [Math]::Abs($y2-$y1) + 100
  [void]$conns.AppendLine(@"
				<$tag Background="rgb(122, 207, 245)" ConnectorLabelOrientation="4" ConnectorLineJumps="4" ConnectorStyle="Follow Diagram" CreatorDiagramType="UseCaseDiagram" Foreground="rgb(0, 0, 0)" From="$($a.S)" FromConnectType="0" FromPinType="1" FromShapeXDiff="0" FromShapeYDiff="0" Height="$bh" Id="$c" MetaModelElement="$m" Model="$m" ModelElementNameAlignment="9" PaintThroughLabel="2" RequestRebuild="false" Selectable="true" ShowConnectorName="2" ShowStereotypes="true" To="$($b.S)" ToConnectType="0" ToPinType="1" ToShapeXDiff="0" ToShapeYDiff="0" UseFromShapeCenter="true" UseToShapeCenter="true" Width="$bw" X="$bx" Y="$by" ZOrder="$($script:z)">
					<ElementFont Color="rgb(0, 0, 0)" Name="Dialog" Size="11" Style="0"/>
					<Line Cap="0" Color="rgb(0, 0, 0)" Transparency="0" Weight="1.0">
						<Stroke/>
					</Line>
					<Caption Height="$capH" InternalHeight="-2147483648" InternalWidth="-2147483648" Side="None" Visible="true" Width="$capW" X="$([int](($x1+$x2)/2 - $capW/2))" Y="$([int](($y1+$y2)/2 - $capH))"/>
					<Points>
						<Point X="$x1.0" Y="$y1.0"/>
						<Point X="$x2.0" Y="$y2.0"/>
					</Points>
				</$tag>
"@)
  $script:z++
}

function Add-Actor($code, $name, $x, $y) {
  $m = New-Id; $s = New-Id; $w = 40; $h = 70
  $el[$code] = @{ M=$m; S=$s; X=$x; Y=$y; W=$w; H=$h; Name=$name; Kind='Actor' }
  [void]$models.AppendLine(@"
		<Actor Abstract="false" BusinessModel="false" Id="$m" Leaf="false" Name="$(Esc $name)" Root="false" Visibility="public">
			<MasterView>
				<Actor Idref="$s" Name="$(Esc $name)"/>
			</MasterView>
		</Actor>
"@)
  $cw = 8 * $name.Length; $cx = [int]($x + $w/2 - $cw/2); $cy = $y + $h
  [void]$shapes.AppendLine(@"
				<Actor Background="rgb(122, 207, 245)" ConnectToPoint="true" ConnectionPointType="2" CoverConnector="false" CreatorDiagramType="UseCaseDiagram" DisplayOption="3" Foreground="rgb(0, 0, 0)" Height="$h" Id="$s" MetaModelElement="$m" Model="$m" ModelElementNameAlignment="9" Name="$(Esc $name)" OverrideAppearanceWithStereotypeIcon="true" PresentationOption="4" PrimitiveShapeType="0" RequestDefaultSize="false" RequestFitSize="false" RequestResetCaption="false" Selectable="true" Width="$w" X="$x" Y="$y" ZOrder="$($script:z)">
					<ElementFont Color="rgb(0, 0, 0)" Name="Dialog" Size="11" Style="0"/>
					<Line Cap="0" Color="rgb(0, 0, 0)" Transparency="0" Weight="1.0">
						<Stroke/>
					</Line>
					<Caption Height="15" InternalHeight="-2147483648" InternalWidth="-2147483648" Side="South" Visible="true" Width="$cw" X="$cx" Y="$cy"/>
					<FillColor Color="rgb(122, 207, 245)" Style="1" Transparency="0" Type="1"/>
				</Actor>
"@)
  $script:z++
}

function Add-UseCase($code, $name, $x, $y) {
  $m = New-Id; $s = New-Id; $w = 210; $h = 50
  $el[$code] = @{ M=$m; S=$s; X=$x; Y=$y; W=$w; H=$h; Name=$name; Kind='UseCase' }
  [void]$models.AppendLine(@"
		<UseCase Abstract="false" BusinessModel="false" Id="$m" Leaf="false" Name="$(Esc $name)" Root="false" UserID="$code">
			<MasterView>
				<UseCase Idref="$s" Name="$(Esc $name)"/>
			</MasterView>
		</UseCase>
"@)
  [void]$shapes.AppendLine(@"
				<UseCase Background="rgb(122, 207, 245)" ConnectToPoint="true" ConnectionPointType="2" CoverConnector="false" DisplayOption="3" Foreground="rgb(0, 0, 0)" Height="$h" Id="$s" MetaModelElement="$m" Model="$m" ModelElementNameAlignment="9" Name="$(Esc $name)" OverrideAppearanceWithStereotypeIcon="true" PresentationOption="4" PrimitiveShapeType="0" RequestDefaultSize="false" RequestFitSize="false" RequestResetCaption="false" Selectable="true" ShowExtensionPoint="true" Width="$w" X="$x" Y="$y" ZOrder="$($script:z)">
					<ElementFont Color="rgb(0, 0, 0)" Name="Dialog" Size="11" Style="0"/>
					<Line Cap="0" Color="rgb(0, 0, 0)" Transparency="0" Weight="1.0">
						<Stroke/>
					</Line>
					<Caption Height="$h" InternalHeight="-2147483648" InternalWidth="-2147483648" Side="Center" Visible="true" Width="$w" X="0" Y="0"/>
					<FillColor Color="rgb(122, 207, 245)" Style="1" Transparency="0" Type="1"/>
				</UseCase>
"@)
  $script:z++
}

function Add-Assoc($fromCode, $toCode) {
  $a = $el[$fromCode]; $b = $el[$toCode]
  $m = New-Id; $e1 = New-Id; $q1 = New-Id; $e2 = New-Id; $q2 = New-Id; $c = New-Id
  [void]$assocModels.AppendLine(@"
						<Association Abstract="false" Derived="false" Direction="From To" EndRelationshipFromMetaModelElement="$($a.M)" EndRelationshipToMetaModelElement="$($b.M)" FinalSpecialization="false" Id="$m" Leaf="false" Visibility="Unspecified">
							<FromEnd>
								<AssociationEnd AggregationKind="None" Derived="false" DerivedUnion="false" EndModelElement="$($a.M)" Id="$e1" Leaf="false" Multiplicity="Unspecified" Navigable="Navigable" ReadOnly="false" Static="false" Visibility="Unspecified">
									<Qualifier>
										<Qualifier Id="$q1" Name=""/>
									</Qualifier>
									<Type>
										<$($a.Kind) Idref="$($a.M)" Name="$(Esc $a.Name)"/>
									</Type>
								</AssociationEnd>
							</FromEnd>
							<ToEnd>
								<AssociationEnd AggregationKind="None" Derived="false" DerivedUnion="false" EndModelElement="$($b.M)" Id="$e2" Leaf="false" Multiplicity="Unspecified" Navigable="Navigable" ReadOnly="false" Static="false" Visibility="Unspecified">
									<Qualifier>
										<Qualifier Id="$q2" Name=""/>
									</Qualifier>
									<Type>
										<$($b.Kind) Idref="$($b.M)" Name="$(Esc $b.Name)"/>
									</Type>
								</AssociationEnd>
							</ToEnd>
							<MasterView>
								<Association Idref="$c"/>
							</MasterView>
						</Association>
"@)
  # sisi kanan aktor -> sisi kiri use case
  Add-Connector 'Association' $c $m $a $b ($a.X + $a.W) ($a.Y + [int]($a.H/2)) $b.X ($b.Y + [int]($b.H/2))
}

# Include/Extend/Generalization: relasi sederhana dengan atribut From/To (TEBAKAN).
function Add-Rel($kind, $fromCode, $toCode, $x1, $y1, $x2, $y2) {
  $a = $el[$fromCode]; $b = $el[$toCode]
  $m = New-Id; $c = New-Id
  [void]$relModels[$kind].AppendLine(@"
						<$kind From="$($a.M)" Id="$m" Name="" To="$($b.M)">
$(if ($stereo.ContainsKey($kind)) { "							<Stereotypes>`r`n								<Stereotype Idref=`"$($stereo[$kind].Id)`" Name=`"$($stereo[$kind].Name)`"/>`r`n							</Stereotypes>" })
							<MasterView>
								<$kind Idref="$c"/>
							</MasterView>
						</$kind>
"@)
  if ($kind -eq 'Generalization') { Add-Connector $kind $c $m $a $b $x1 $y1 $x2 $y2 } else { Add-Connector $kind $c $m $a $b $x1 $y1 $x2 $y2 70 15 }
}

# ---------- Tata letak ----------
$colA = 320; $colB = 620; $top = 60; $gap = 65
$kolomA = @(
  @('UC01','Mendaftar Akun'), @('UC02','Masuk ke Aplikasi'), @('UC03','Mencari Lapangan Terdekat'),
  @('UC04','Melihat Peta Lapangan'), @('UC06','Melihat Detail Lapangan'), @('UC09','Membatalkan Reservasi'),
  @('UC10','Membuat Aktivitas Bermain'), @('UC11','Bergabung ke Aktivitas Bermain'), @('UC12','Menanggapi Permintaan Gabung'),
  @('UC13','Membatalkan Keikutsertaan'), @('UC14','Membatalkan Aktivitas Bermain'), @('UC15','Mengelola Post Forum'),
  @('UC16','Mengomentari Post Forum'), @('UC17','Melihat Notifikasi'), @('UC18','Mengelola Profil'),
  @('UC19','Mengelola Lapangan'), @('UC20','Menanggapi Reservasi')
)
$baris = 0
foreach ($u in $kolomA) { Add-UseCase $u[0] $u[1] $colA ($top + $baris * $gap); $baris++ }
Add-UseCase 'UC05' 'Menghitung Jarak Lapangan' $colB ($top + 2 * $gap + 32)
Add-UseCase 'UC07' 'Memberi Rating Lapangan' $colB ($top + 4 * $gap - 35)
Add-UseCase 'UC08' 'Mengajukan Reservasi' $colB ($top + 4 * $gap + 35)

Add-Actor 'Pengguna' 'Pengguna' 80 ($top + 7 * $gap + 25 - 35)
Add-Actor 'Mitra' 'Mitra' 80 ($top + [int](15.5 * $gap) + 25 - 35)

foreach ($k in 'UC01','UC02','UC03','UC04','UC06','UC09','UC10','UC11','UC12','UC13','UC14','UC15','UC16','UC17','UC18') { Add-Assoc 'Pengguna' $k }
foreach ($k in 'UC19','UC20') { Add-Assoc 'Mitra' $k }

$relC1 = New-Id; $relC2 = New-Id; $dg = New-Id
# ---- ID di atas sama dengan berkas uji pertama; tambahan baru dimulai di sini ----

# System "Sport Space" (TEBAKAN): kotak di belakang semua use case, ZOrder 0
$sysM = New-Id; $sysS = New-Id
$sysX = 280; $sysY = 20; $sysW = ($colB + 210 + 40) - $sysX; $sysH = ($top + 16 * $gap + 50 + 30) - $sysY
[void]$models.AppendLine(@"
		<System Id="$sysM" Name="Sport Space">
			<MasterView>
				<System Idref="$sysS" Name="Sport Space"/>
			</MasterView>
		</System>
"@)
[void]$shapes.Insert(0, @"
				<System Background="rgb(255, 255, 255)" Foreground="rgb(0, 0, 0)" Height="$sysH" Id="$sysS" MetaModelElement="$sysM" Model="$sysM" Name="Sport Space" Selectable="true" Width="$sysW" X="$sysX" Y="$sysY" ZOrder="0">
					<ElementFont Color="rgb(0, 0, 0)" Name="Dialog" Size="11" Style="1"/>
					<Line Cap="0" Color="rgb(0, 0, 0)" Transparency="0" Weight="1.0">
						<Stroke/>
					</Line>
					<FillColor Color="rgb(255, 255, 255)" Style="1" Transparency="0" Type="1"/>
				</System>

"@)

$relCInc = New-Id; $relCExt = New-Id; $relCGen = New-Id
$u = $el
# include: dari use case dasar (kanan) ke use case yang di-include (kiri)
Add-Rel 'Include' 'UC03' 'UC05' ($u.UC03.X + 210) ($u.UC03.Y + 25) $u.UC05.X ($u.UC05.Y + 25)
Add-Rel 'Include' 'UC04' 'UC05' ($u.UC04.X + 210) ($u.UC04.Y + 25) $u.UC05.X ($u.UC05.Y + 25)
# extend: di VP, From = use case dasar dan To = use case perluasan; kepala panah digambar di From
# (sudah diuji 8 Des: From=perluasan membuat panah terbalik). Titik garis ikut dari From ke To.
Add-Rel 'Extend' 'UC06' 'UC07' ($u.UC06.X + 210) ($u.UC06.Y + 25) $u.UC07.X ($u.UC07.Y + 25)
Add-Rel 'Extend' 'UC06' 'UC08' ($u.UC06.X + 210) ($u.UC06.Y + 25) $u.UC08.X ($u.UC08.Y + 25)
# generalisasi: From = induk (Pengguna), To = turunan (Mitra), mengikuti konvensi Open API VP (TEBAKAN)
Add-Rel 'Generalization' 'Pengguna' 'Mitra' ($u.Pengguna.X + 20) ($u.Pengguna.Y + 70 + 20) ($u.Mitra.X + 20) $u.Mitra.Y

function Container($id, $name, $sb) {
  return @"
				<ModelRelationshipContainer Id="$id" Name="$name">
					<ModelChildren>
$($sb.ToString().TrimEnd())
					</ModelChildren>
				</ModelRelationshipContainer>
"@
}

$xml = @"
<?xml version="1.0" encoding="UTF-8"?>
<Project Author="galih" DocumentationType="html" ExportedFromDifferentName="false" ExporterVersion="16.1.1" Name="Sport Space UML" UmlVersion="2.x" Xml_structure="simple">
	<Models>
		<Stereotype Abstract="false" BaseType="Include" Id="$($stereo.Include.Id)" Leaf="false" Name="include" Root="false"/>
		<Stereotype Abstract="false" BaseType="Extend" Id="$($stereo.Extend.Id)" Leaf="false" Name="extend" Root="false"/>
$($models.ToString().TrimEnd())
		<ModelRelationshipContainer Id="$relC1" Name="relationships">
			<ModelChildren>
$(Container $relC2 'Association' $assocModels)
$(Container $relCInc 'Include' $relModels.Include)
$(Container $relCExt 'Extend' $relModels.Extend)
$(Container $relCGen 'Generalization' $relModels.Generalization)
			</ModelChildren>
		</ModelRelationshipContainer>
	</Models>
	<Diagrams>
		<UseCaseDiagram AlignToGrid="false" AutoFitShapesSize="false" ConnectionPointStyle="0" ConnectorStyle="1" DiagramBackground="rgb(255, 255, 255)" Editable="true" Height="1300" Id="$dg" Maximized="true" ModelElementNameAlignment="4" Name="Gambar 3.4 Use Case Diagram Sport Space" ShowDiagramFrame="false" ShowStereotypes="true" ShowUseCaseExtensionPoint="true" ShowUseCaseId="false" Width="1000" X="0" Y="0" ZoomRatio="1.0">
			<Shapes>
$($shapes.ToString().TrimEnd())
			</Shapes>
			<Connectors>
$($conns.ToString().TrimEnd())
			</Connectors>
		</UseCaseDiagram>
	</Diagrams>
</Project>
"@
$dir = Split-Path -Parent $Out
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
[System.IO.File]::WriteAllText($Out, $xml, (New-Object System.Text.UTF8Encoding($false)))
"OK: $Out  (id terpakai: $($script:n))"
