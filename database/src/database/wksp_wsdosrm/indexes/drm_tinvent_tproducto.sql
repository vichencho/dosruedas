create index wksp_wsdosrm.drm_tinvent_tproducto on
    wksp_wsdosrm.drm_tinvent (
        invent_tproducto
    );


-- sqlcl_snapshot {"hash":"7b8d5690b5bb9f75bfc2c7c6309317dd31bdec0c","type":"INDEX","name":"DRM_TINVENT_TPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TINVENT_TPRODUCTO</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TINVENT</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>INVENT_TPRODUCTO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}