import bpy
s=bpy.context.scene
# Toon pass thresholds the actual surface normals into shadow, body and highlight.
def cel():
    s.view_settings.view_transform='Standard'
    s.view_settings.look='None'
    s.cycles.use_denoising=False
    for m in bpy.data.materials:
        if not m.node_tree:continue
        tree=m.node_tree
        color=m.diffuse_color[:3]
        fabric=tree.nodes.get('Woven detail')
        for old in list(tree.nodes):
            if old!=fabric:tree.nodes.remove(old)
        def node(n):return tree.nodes.new('ShaderNode'+n)
        normal=node('NewGeometry')
        dot=node('VectorMath');dot.operation='DOT_PRODUCT'
        dot.inputs[1].default_value=(.54,-.48,.69)
        ramp=node('ValToRGB')
        ramp.color_ramp.interpolation='CONSTANT'
        a,z=ramp.color_ramp.elements
        a.color=tuple(v*t for v,t in zip(color,(.34,.36,.52)))+(1,)
        z.position=.74
        z.color=tuple(min(1,v*1.23+.016) for v in color)+(1,)
        mid=ramp.color_ramp.elements.new(.13)
        mid.color=tuple(v*.86 for v in color)+(1,)
        em=node('Emission')
        tree.links.new(normal.outputs['Normal'],dot.inputs[0])
        tree.links.new(dot.outputs['Value'],ramp.inputs[0])
        color_out=ramp.outputs['Color']
        if fabric:
            mix=node('MixRGB')
            mix.blend_type='MULTIPLY'
            mix.inputs[0].default_value=1.
            tree.links.new(color_out,mix.inputs[1])
            tree.links.new(fabric.outputs[0],mix.inputs[2])
            color_out=mix.outputs[0]
        tree.links.new(color_out,em.inputs['Color'])
        tree.links.new(em.outputs[0],node('OutputMaterial').inputs['Surface'])
