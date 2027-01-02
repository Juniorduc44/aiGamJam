extends Control

# Shared 1280 x 720 canvas. The project's canvas_items stretch scales it with the HUD.
const MINT := Color("#67efcc")
const INK := Color("#08131c")
const TEXT := Color("#edf6fa")
const MUTED := Color("#adc2d0")
const GOLD := Color("#ffd08a")
const LINE := Color("#294353")
const CARD := Color("#122533")

func _init():
    size = Vector2(1280,720)

func _draw():
    draw_rect(Rect2(Vector2.ZERO,size),INK)
    var origin := Vector2(1110,85)
    for i in 28:
        draw_arc(origin,35+i*16,0,TAU,180,Color("#132934"),1,true)
    draw_line(Vector2(72,595),Vector2(1208,595),LINE)
    # Signal mark
    for i in 5:
        var h = [7,15,25,15,7][i]
        draw_rect(Rect2(72+i*6,48-h*.5,3,h),MINT)

static func box(fill, edge, radius := 10):
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = edge
    style.set_corner_radius_all(radius)
    style.set_border_width_all(1)
    return style

func card(x,y,w,h):
    var item := Panel.new()
    add_child(item)
    item.position = Vector2(x,y)
    item.size = Vector2(w,h)
    item.add_theme_stylebox_override("panel",box(CARD,LINE,14))
    return item

func caption(title,x,y,px,tint := TEXT,parent = self):
    var item := Label.new()
    parent.add_child(item)
    item.text = title
    item.position = Vector2(x,y)
    item.add_theme_font_size_override("font_size",px)
    item.add_theme_color_override("font_color",tint)
    item.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return item

func heading(section,title):
    caption("DEAD SIGNAL    /    "+section,112,37,15,MINT)
    return caption(title,70,69,42)

static func skin(item, primary := false, active := false):
    var base = MINT if primary else Color("#143c40") if active else CARD
    var hover = Color("#98ffe0") if primary else Color("#22505a") if active else Color("#203c4e")
    var edge = MINT if primary or active else LINE
    item.add_theme_stylebox_override("normal",box(base,edge))
    item.add_theme_stylebox_override("hover",box(hover,MINT))
    item.add_theme_stylebox_override("pressed",box(base.darkened(.18),MINT))
    var ring = box(Color.TRANSPARENT,GOLD,13)
    ring.set_border_width_all(2)
    ring.set_expand_margin_all(3)
    item.add_theme_stylebox_override("focus",ring)
    for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
        item.add_theme_color_override(state,INK if primary else TEXT)

func button(title,x,y,w,h,callback,primary := false,item := Button.new()):
    add_child(item)
    item.text = title
    item.position = Vector2(x,y)
    item.size = Vector2(w,h)
    item.add_theme_font_size_override("font_size",18)
    skin(item,primary)
    item.pressed.connect(callback)
    return item
