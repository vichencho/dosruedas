create index wksp_wsdosrm.drm_tlibronotas_tproducto on
    wksp_wsdosrm.drm_tlibronotas (
        libronotas_tproducto
    );


-- sqlcl_snapshot {"hash":"fcaf01ca9455020f760ecc9d34173c6b87f773e0","type":"INDEX","name":"DRM_TLIBRONOTAS_TPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TLIBRONOTAS_TPRODUCTO</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TLIBRONOTAS</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>LIBRONOTAS_TPRODUCTO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}