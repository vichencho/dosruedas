create index wksp_wsdosrm.drm_tinvent_tsede on
    wksp_wsdosrm.drm_tinvent (
        invent_tsede
    );


-- sqlcl_snapshot {"hash":"d4f39ea38963e94534d8a3bc123bd3a575ade375","type":"INDEX","name":"DRM_TINVENT_TSEDE","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TINVENT_TSEDE</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TINVENT</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>INVENT_TSEDE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}