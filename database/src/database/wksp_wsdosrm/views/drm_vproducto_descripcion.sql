create or replace force editionable view wksp_wsdosrm.drm_vproducto_descripcion (
    producto_id,
    producto_producto,
    marca_marca,
    producto_marca,
    producto_marca_2
) as
    select
        p.producto_id,
        p.producto_producto,
        m.marca_marca,
        p.producto_producto
        || ' '
        || m.marca_marca producto_marca,
        p.producto_producto
        || ' "Marca: '
        || m.marca_marca
        || '"'           producto_marca_2
    from
        drm_tproducto p
        left join drm_tmarca    m on m.marca_id = p.producto_tmarca;


-- sqlcl_snapshot {"hash":"461c3c2d57f41b0e5a003ddd4ee9e400fd3eb674","type":"VIEW","name":"DRM_VPRODUCTO_DESCRIPCION","schemaName":"WKSP_WSDOSRM","sxml":""}