create or replace force editionable view wksp_wsdosrm.dmm_vproducto_descripcion (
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
        dmm_tproducto p
        left join drm_tmarca    m on m.marca_id = p.producto_tmarca;


-- sqlcl_snapshot {"hash":"48f5aa3d842842a7459b10b79e382b8f776b1c0c","type":"VIEW","name":"DMM_VPRODUCTO_DESCRIPCION","schemaName":"WKSP_WSDOSRM","sxml":""}